import '../schema/types/filters.graphql.dart';

import 'dart:async';

import 'entities/common.graphql.dart';
import 'entities/galleries.graphql.dart';

import 'package:champ/data/graphql/scalars.dart';
import 'package:flutter/widgets.dart' as widgets;
import 'package:gql/ast.dart';
import 'package:graphql/client.dart' as graphql;
import 'package:graphql_flutter/graphql_flutter.dart' as graphql_flutter;

class Variables$Query$FeedIndexScenes {
  factory Variables$Query$FeedIndexScenes({
    Input$FindFilterType? filter,
    Input$SceneFilterType? scene_filter,
    List<String>? ids,
  }) => Variables$Query$FeedIndexScenes._({
    if (filter != null) r'filter': filter,
    if (scene_filter != null) r'scene_filter': scene_filter,
    if (ids != null) r'ids': ids,
  });

  Variables$Query$FeedIndexScenes._(this._$data);

  factory Variables$Query$FeedIndexScenes.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('filter')) {
      final l$filter = data['filter'];
      result$data['filter'] = l$filter == null
          ? null
          : Input$FindFilterType.fromJson((l$filter as Map<String, dynamic>));
    }
    if (data.containsKey('scene_filter')) {
      final l$scene_filter = data['scene_filter'];
      result$data['scene_filter'] = l$scene_filter == null
          ? null
          : Input$SceneFilterType.fromJson(
              (l$scene_filter as Map<String, dynamic>),
            );
    }
    if (data.containsKey('ids')) {
      final l$ids = data['ids'];
      result$data['ids'] = (l$ids as List<dynamic>?)
          ?.map((e) => (e as String))
          .toList();
    }
    return Variables$Query$FeedIndexScenes._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$FindFilterType? get filter =>
      (_$data['filter'] as Input$FindFilterType?);

  Input$SceneFilterType? get scene_filter =>
      (_$data['scene_filter'] as Input$SceneFilterType?);

  List<String>? get ids => (_$data['ids'] as List<String>?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('filter')) {
      final l$filter = filter;
      result$data['filter'] = l$filter?.toJson();
    }
    if (_$data.containsKey('scene_filter')) {
      final l$scene_filter = scene_filter;
      result$data['scene_filter'] = l$scene_filter?.toJson();
    }
    if (_$data.containsKey('ids')) {
      final l$ids = ids;
      result$data['ids'] = l$ids?.map((e) => e).toList();
    }
    return result$data;
  }

  CopyWith$Variables$Query$FeedIndexScenes<Variables$Query$FeedIndexScenes>
  get copyWith => CopyWith$Variables$Query$FeedIndexScenes(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$FeedIndexScenes ||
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
    final l$scene_filter = scene_filter;
    final lOther$scene_filter = other.scene_filter;
    if (_$data.containsKey('scene_filter') !=
        other._$data.containsKey('scene_filter')) {
      return false;
    }
    if (l$scene_filter != lOther$scene_filter) {
      return false;
    }
    final l$ids = ids;
    final lOther$ids = other.ids;
    if (_$data.containsKey('ids') != other._$data.containsKey('ids')) {
      return false;
    }
    if (l$ids != null && lOther$ids != null) {
      if (l$ids.length != lOther$ids.length) {
        return false;
      }
      for (int i = 0; i < l$ids.length; i++) {
        final l$ids$entry = l$ids[i];
        final lOther$ids$entry = lOther$ids[i];
        if (l$ids$entry != lOther$ids$entry) {
          return false;
        }
      }
    } else if (l$ids != lOther$ids) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$filter = filter;
    final l$scene_filter = scene_filter;
    final l$ids = ids;
    return Object.hashAll([
      _$data.containsKey('filter') ? l$filter : const {},
      _$data.containsKey('scene_filter') ? l$scene_filter : const {},
      _$data.containsKey('ids')
          ? l$ids == null
                ? null
                : Object.hashAll(l$ids.map((v) => v))
          : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$FeedIndexScenes<TRes> {
  factory CopyWith$Variables$Query$FeedIndexScenes(
    Variables$Query$FeedIndexScenes instance,
    TRes Function(Variables$Query$FeedIndexScenes) then,
  ) = _CopyWithImpl$Variables$Query$FeedIndexScenes;

  factory CopyWith$Variables$Query$FeedIndexScenes.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$FeedIndexScenes;

  TRes call({
    Input$FindFilterType? filter,
    Input$SceneFilterType? scene_filter,
    List<String>? ids,
  });
}

class _CopyWithImpl$Variables$Query$FeedIndexScenes<TRes>
    implements CopyWith$Variables$Query$FeedIndexScenes<TRes> {
  _CopyWithImpl$Variables$Query$FeedIndexScenes(this._instance, this._then);

  final Variables$Query$FeedIndexScenes _instance;

  final TRes Function(Variables$Query$FeedIndexScenes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? filter = _undefined,
    Object? scene_filter = _undefined,
    Object? ids = _undefined,
  }) => _then(
    Variables$Query$FeedIndexScenes._({
      ..._instance._$data,
      if (filter != _undefined) 'filter': (filter as Input$FindFilterType?),
      if (scene_filter != _undefined)
        'scene_filter': (scene_filter as Input$SceneFilterType?),
      if (ids != _undefined) 'ids': (ids as List<String>?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$FeedIndexScenes<TRes>
    implements CopyWith$Variables$Query$FeedIndexScenes<TRes> {
  _CopyWithStubImpl$Variables$Query$FeedIndexScenes(this._res);

  TRes _res;

  call({
    Input$FindFilterType? filter,
    Input$SceneFilterType? scene_filter,
    List<String>? ids,
  }) => _res;
}

class Query$FeedIndexScenes {
  Query$FeedIndexScenes({required this.findScenes, this.$__typename = 'Query'});

  factory Query$FeedIndexScenes.fromJson(Map<String, dynamic> json) {
    final l$findScenes = json['findScenes'];
    final l$$__typename = json['__typename'];
    return Query$FeedIndexScenes(
      findScenes: Query$FeedIndexScenes$findScenes.fromJson(
        (l$findScenes as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$FeedIndexScenes$findScenes findScenes;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findScenes = findScenes;
    _resultData['findScenes'] = l$findScenes.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findScenes = findScenes;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findScenes, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FeedIndexScenes || runtimeType != other.runtimeType) {
      return false;
    }
    final l$findScenes = findScenes;
    final lOther$findScenes = other.findScenes;
    if (l$findScenes != lOther$findScenes) {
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

extension UtilityExtension$Query$FeedIndexScenes on Query$FeedIndexScenes {
  CopyWith$Query$FeedIndexScenes<Query$FeedIndexScenes> get copyWith =>
      CopyWith$Query$FeedIndexScenes(this, (i) => i);
}

abstract class CopyWith$Query$FeedIndexScenes<TRes> {
  factory CopyWith$Query$FeedIndexScenes(
    Query$FeedIndexScenes instance,
    TRes Function(Query$FeedIndexScenes) then,
  ) = _CopyWithImpl$Query$FeedIndexScenes;

  factory CopyWith$Query$FeedIndexScenes.stub(TRes res) =
      _CopyWithStubImpl$Query$FeedIndexScenes;

  TRes call({
    Query$FeedIndexScenes$findScenes? findScenes,
    String? $__typename,
  });
  CopyWith$Query$FeedIndexScenes$findScenes<TRes> get findScenes;
}

class _CopyWithImpl$Query$FeedIndexScenes<TRes>
    implements CopyWith$Query$FeedIndexScenes<TRes> {
  _CopyWithImpl$Query$FeedIndexScenes(this._instance, this._then);

  final Query$FeedIndexScenes _instance;

  final TRes Function(Query$FeedIndexScenes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findScenes = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FeedIndexScenes(
      findScenes: findScenes == _undefined || findScenes == null
          ? _instance.findScenes
          : (findScenes as Query$FeedIndexScenes$findScenes),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$FeedIndexScenes$findScenes<TRes> get findScenes {
    final local$findScenes = _instance.findScenes;
    return CopyWith$Query$FeedIndexScenes$findScenes(
      local$findScenes,
      (e) => call(findScenes: e),
    );
  }
}

class _CopyWithStubImpl$Query$FeedIndexScenes<TRes>
    implements CopyWith$Query$FeedIndexScenes<TRes> {
  _CopyWithStubImpl$Query$FeedIndexScenes(this._res);

  TRes _res;

  call({Query$FeedIndexScenes$findScenes? findScenes, String? $__typename}) =>
      _res;

  CopyWith$Query$FeedIndexScenes$findScenes<TRes> get findScenes =>
      CopyWith$Query$FeedIndexScenes$findScenes.stub(_res);
}

const documentNodeQueryFeedIndexScenes = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'FeedIndexScenes'),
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
          variable: VariableNode(name: NameNode(value: 'scene_filter')),
          type: NamedTypeNode(
            name: NameNode(value: 'SceneFilterType'),
            isNonNull: false,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'ids')),
          type: ListTypeNode(
            type: NamedTypeNode(name: NameNode(value: 'ID'), isNonNull: true),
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
            name: NameNode(value: 'findScenes'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: VariableNode(name: NameNode(value: 'filter')),
              ),
              ArgumentNode(
                name: NameNode(value: 'scene_filter'),
                value: VariableNode(name: NameNode(value: 'scene_filter')),
              ),
              ArgumentNode(
                name: NameNode(value: 'ids'),
                value: VariableNode(name: NameNode(value: 'ids')),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'scenes'),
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
                        name: NameNode(value: 'title'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'rating100'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'play_count'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'last_played_at'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'created_at'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'updated_at'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'organized'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'studio'),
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
                              name: NameNode(value: 'name'),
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
                        name: NameNode(value: 'scene_markers'),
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
                        name: NameNode(value: 'files'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: SelectionSetNode(
                          selections: [
                            FieldNode(
                              name: NameNode(value: 'duration'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(value: 'path'),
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
Query$FeedIndexScenes _parserFn$Query$FeedIndexScenes(
  Map<String, dynamic> data,
) => Query$FeedIndexScenes.fromJson(data);
typedef OnQueryComplete$Query$FeedIndexScenes = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$FeedIndexScenes?,
);

class Options$Query$FeedIndexScenes
    extends graphql.QueryOptions<Query$FeedIndexScenes> {
  Options$Query$FeedIndexScenes({
    String? operationName,
    Variables$Query$FeedIndexScenes? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FeedIndexScenes? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$FeedIndexScenes? onComplete,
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
                 data == null ? null : _parserFn$Query$FeedIndexScenes(data),
               ),
         onError: onError,
         document: documentNodeQueryFeedIndexScenes,
         parserFn: _parserFn$Query$FeedIndexScenes,
       );

  final OnQueryComplete$Query$FeedIndexScenes? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$FeedIndexScenes
    extends graphql.WatchQueryOptions<Query$FeedIndexScenes> {
  WatchOptions$Query$FeedIndexScenes({
    String? operationName,
    Variables$Query$FeedIndexScenes? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FeedIndexScenes? typedOptimisticResult,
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
         document: documentNodeQueryFeedIndexScenes,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$FeedIndexScenes,
       );
}

class FetchMoreOptions$Query$FeedIndexScenes extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$FeedIndexScenes({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$FeedIndexScenes? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryFeedIndexScenes,
       );
}

extension ClientExtension$Query$FeedIndexScenes on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$FeedIndexScenes>> query$FeedIndexScenes([
    Options$Query$FeedIndexScenes? options,
  ]) async => await this.query(options ?? Options$Query$FeedIndexScenes());

  graphql.ObservableQuery<Query$FeedIndexScenes> watchQuery$FeedIndexScenes([
    WatchOptions$Query$FeedIndexScenes? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$FeedIndexScenes());

  void writeQuery$FeedIndexScenes({
    required Query$FeedIndexScenes data,
    Variables$Query$FeedIndexScenes? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryFeedIndexScenes),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$FeedIndexScenes? readQuery$FeedIndexScenes({
    Variables$Query$FeedIndexScenes? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryFeedIndexScenes,
        ),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$FeedIndexScenes.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$FeedIndexScenes>
useQuery$FeedIndexScenes([Options$Query$FeedIndexScenes? options]) =>
    graphql_flutter.useQuery(options ?? Options$Query$FeedIndexScenes());
graphql.ObservableQuery<Query$FeedIndexScenes> useWatchQuery$FeedIndexScenes([
  WatchOptions$Query$FeedIndexScenes? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$FeedIndexScenes(),
);

class Query$FeedIndexScenes$Widget
    extends graphql_flutter.Query<Query$FeedIndexScenes> {
  Query$FeedIndexScenes$Widget({
    widgets.Key? key,
    Options$Query$FeedIndexScenes? options,
    required graphql_flutter.QueryBuilder<Query$FeedIndexScenes> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$FeedIndexScenes(),
         builder: builder,
       );
}

class Query$FeedIndexScenes$findScenes {
  Query$FeedIndexScenes$findScenes({
    required this.scenes,
    this.$__typename = 'FindScenesResultType',
  });

  factory Query$FeedIndexScenes$findScenes.fromJson(Map<String, dynamic> json) {
    final l$scenes = json['scenes'];
    final l$$__typename = json['__typename'];
    return Query$FeedIndexScenes$findScenes(
      scenes: (l$scenes as List<dynamic>)
          .map(
            (e) => Query$FeedIndexScenes$findScenes$scenes.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Query$FeedIndexScenes$findScenes$scenes> scenes;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$scenes = scenes;
    _resultData['scenes'] = l$scenes.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$scenes = scenes;
    final l$$__typename = $__typename;
    return Object.hashAll([
      Object.hashAll(l$scenes.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FeedIndexScenes$findScenes ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$scenes = scenes;
    final lOther$scenes = other.scenes;
    if (l$scenes.length != lOther$scenes.length) {
      return false;
    }
    for (int i = 0; i < l$scenes.length; i++) {
      final l$scenes$entry = l$scenes[i];
      final lOther$scenes$entry = lOther$scenes[i];
      if (l$scenes$entry != lOther$scenes$entry) {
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

extension UtilityExtension$Query$FeedIndexScenes$findScenes
    on Query$FeedIndexScenes$findScenes {
  CopyWith$Query$FeedIndexScenes$findScenes<Query$FeedIndexScenes$findScenes>
  get copyWith => CopyWith$Query$FeedIndexScenes$findScenes(this, (i) => i);
}

abstract class CopyWith$Query$FeedIndexScenes$findScenes<TRes> {
  factory CopyWith$Query$FeedIndexScenes$findScenes(
    Query$FeedIndexScenes$findScenes instance,
    TRes Function(Query$FeedIndexScenes$findScenes) then,
  ) = _CopyWithImpl$Query$FeedIndexScenes$findScenes;

  factory CopyWith$Query$FeedIndexScenes$findScenes.stub(TRes res) =
      _CopyWithStubImpl$Query$FeedIndexScenes$findScenes;

  TRes call({
    List<Query$FeedIndexScenes$findScenes$scenes>? scenes,
    String? $__typename,
  });
  TRes scenes(
    Iterable<Query$FeedIndexScenes$findScenes$scenes> Function(
      Iterable<
        CopyWith$Query$FeedIndexScenes$findScenes$scenes<
          Query$FeedIndexScenes$findScenes$scenes
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$FeedIndexScenes$findScenes<TRes>
    implements CopyWith$Query$FeedIndexScenes$findScenes<TRes> {
  _CopyWithImpl$Query$FeedIndexScenes$findScenes(this._instance, this._then);

  final Query$FeedIndexScenes$findScenes _instance;

  final TRes Function(Query$FeedIndexScenes$findScenes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? scenes = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$FeedIndexScenes$findScenes(
          scenes: scenes == _undefined || scenes == null
              ? _instance.scenes
              : (scenes as List<Query$FeedIndexScenes$findScenes$scenes>),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );

  TRes scenes(
    Iterable<Query$FeedIndexScenes$findScenes$scenes> Function(
      Iterable<
        CopyWith$Query$FeedIndexScenes$findScenes$scenes<
          Query$FeedIndexScenes$findScenes$scenes
        >
      >,
    )
    _fn,
  ) => call(
    scenes: _fn(
      _instance.scenes.map(
        (e) => CopyWith$Query$FeedIndexScenes$findScenes$scenes(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$FeedIndexScenes$findScenes<TRes>
    implements CopyWith$Query$FeedIndexScenes$findScenes<TRes> {
  _CopyWithStubImpl$Query$FeedIndexScenes$findScenes(this._res);

  TRes _res;

  call({
    List<Query$FeedIndexScenes$findScenes$scenes>? scenes,
    String? $__typename,
  }) => _res;

  scenes(_fn) => _res;
}

class Query$FeedIndexScenes$findScenes$scenes {
  Query$FeedIndexScenes$findScenes$scenes({
    required this.id,
    this.title,
    this.rating100,
    this.play_count,
    this.last_played_at,
    required this.created_at,
    required this.updated_at,
    required this.organized,
    this.studio,
    required this.tags,
    required this.performers,
    required this.scene_markers,
    required this.files,
    this.$__typename = 'Scene',
  });

  factory Query$FeedIndexScenes$findScenes$scenes.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$title = json['title'];
    final l$rating100 = json['rating100'];
    final l$play_count = json['play_count'];
    final l$last_played_at = json['last_played_at'];
    final l$created_at = json['created_at'];
    final l$updated_at = json['updated_at'];
    final l$organized = json['organized'];
    final l$studio = json['studio'];
    final l$tags = json['tags'];
    final l$performers = json['performers'];
    final l$scene_markers = json['scene_markers'];
    final l$files = json['files'];
    final l$$__typename = json['__typename'];
    return Query$FeedIndexScenes$findScenes$scenes(
      id: (l$id as String),
      title: (l$title as String?),
      rating100: (l$rating100 as int?),
      play_count: (l$play_count as int?),
      last_played_at: l$last_played_at == null
          ? null
          : timeFromJson(l$last_played_at),
      created_at: timeFromJson(l$created_at),
      updated_at: timeFromJson(l$updated_at),
      organized: (l$organized as bool),
      studio: l$studio == null
          ? null
          : Query$FeedIndexScenes$findScenes$scenes$studio.fromJson(
              (l$studio as Map<String, dynamic>),
            ),
      tags: (l$tags as List<dynamic>)
          .map(
            (e) => Query$FeedIndexScenes$findScenes$scenes$tags.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      performers: (l$performers as List<dynamic>)
          .map(
            (e) => Query$FeedIndexScenes$findScenes$scenes$performers.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      scene_markers: (l$scene_markers as List<dynamic>)
          .map(
            (e) =>
                Query$FeedIndexScenes$findScenes$scenes$scene_markers.fromJson(
                  (e as Map<String, dynamic>),
                ),
          )
          .toList(),
      files: (l$files as List<dynamic>)
          .map(
            (e) => Query$FeedIndexScenes$findScenes$scenes$files.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String? title;

  final int? rating100;

  final int? play_count;

  final DateTime? last_played_at;

  final DateTime created_at;

  final DateTime updated_at;

  final bool organized;

  final Query$FeedIndexScenes$findScenes$scenes$studio? studio;

  final List<Query$FeedIndexScenes$findScenes$scenes$tags> tags;

  final List<Query$FeedIndexScenes$findScenes$scenes$performers> performers;

  final List<Query$FeedIndexScenes$findScenes$scenes$scene_markers>
  scene_markers;

  final List<Query$FeedIndexScenes$findScenes$scenes$files> files;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$title = title;
    _resultData['title'] = l$title;
    final l$rating100 = rating100;
    _resultData['rating100'] = l$rating100;
    final l$play_count = play_count;
    _resultData['play_count'] = l$play_count;
    final l$last_played_at = last_played_at;
    _resultData['last_played_at'] = l$last_played_at == null
        ? null
        : timeToJson(l$last_played_at);
    final l$created_at = created_at;
    _resultData['created_at'] = timeToJson(l$created_at);
    final l$updated_at = updated_at;
    _resultData['updated_at'] = timeToJson(l$updated_at);
    final l$organized = organized;
    _resultData['organized'] = l$organized;
    final l$studio = studio;
    _resultData['studio'] = l$studio?.toJson();
    final l$tags = tags;
    _resultData['tags'] = l$tags.map((e) => e.toJson()).toList();
    final l$performers = performers;
    _resultData['performers'] = l$performers.map((e) => e.toJson()).toList();
    final l$scene_markers = scene_markers;
    _resultData['scene_markers'] = l$scene_markers
        .map((e) => e.toJson())
        .toList();
    final l$files = files;
    _resultData['files'] = l$files.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$title = title;
    final l$rating100 = rating100;
    final l$play_count = play_count;
    final l$last_played_at = last_played_at;
    final l$created_at = created_at;
    final l$updated_at = updated_at;
    final l$organized = organized;
    final l$studio = studio;
    final l$tags = tags;
    final l$performers = performers;
    final l$scene_markers = scene_markers;
    final l$files = files;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$title,
      l$rating100,
      l$play_count,
      l$last_played_at,
      l$created_at,
      l$updated_at,
      l$organized,
      l$studio,
      Object.hashAll(l$tags.map((v) => v)),
      Object.hashAll(l$performers.map((v) => v)),
      Object.hashAll(l$scene_markers.map((v) => v)),
      Object.hashAll(l$files.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FeedIndexScenes$findScenes$scenes ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$title = title;
    final lOther$title = other.title;
    if (l$title != lOther$title) {
      return false;
    }
    final l$rating100 = rating100;
    final lOther$rating100 = other.rating100;
    if (l$rating100 != lOther$rating100) {
      return false;
    }
    final l$play_count = play_count;
    final lOther$play_count = other.play_count;
    if (l$play_count != lOther$play_count) {
      return false;
    }
    final l$last_played_at = last_played_at;
    final lOther$last_played_at = other.last_played_at;
    if (l$last_played_at != lOther$last_played_at) {
      return false;
    }
    final l$created_at = created_at;
    final lOther$created_at = other.created_at;
    if (l$created_at != lOther$created_at) {
      return false;
    }
    final l$updated_at = updated_at;
    final lOther$updated_at = other.updated_at;
    if (l$updated_at != lOther$updated_at) {
      return false;
    }
    final l$organized = organized;
    final lOther$organized = other.organized;
    if (l$organized != lOther$organized) {
      return false;
    }
    final l$studio = studio;
    final lOther$studio = other.studio;
    if (l$studio != lOther$studio) {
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
    final l$scene_markers = scene_markers;
    final lOther$scene_markers = other.scene_markers;
    if (l$scene_markers.length != lOther$scene_markers.length) {
      return false;
    }
    for (int i = 0; i < l$scene_markers.length; i++) {
      final l$scene_markers$entry = l$scene_markers[i];
      final lOther$scene_markers$entry = lOther$scene_markers[i];
      if (l$scene_markers$entry != lOther$scene_markers$entry) {
        return false;
      }
    }
    final l$files = files;
    final lOther$files = other.files;
    if (l$files.length != lOther$files.length) {
      return false;
    }
    for (int i = 0; i < l$files.length; i++) {
      final l$files$entry = l$files[i];
      final lOther$files$entry = lOther$files[i];
      if (l$files$entry != lOther$files$entry) {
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

extension UtilityExtension$Query$FeedIndexScenes$findScenes$scenes
    on Query$FeedIndexScenes$findScenes$scenes {
  CopyWith$Query$FeedIndexScenes$findScenes$scenes<
    Query$FeedIndexScenes$findScenes$scenes
  >
  get copyWith =>
      CopyWith$Query$FeedIndexScenes$findScenes$scenes(this, (i) => i);
}

abstract class CopyWith$Query$FeedIndexScenes$findScenes$scenes<TRes> {
  factory CopyWith$Query$FeedIndexScenes$findScenes$scenes(
    Query$FeedIndexScenes$findScenes$scenes instance,
    TRes Function(Query$FeedIndexScenes$findScenes$scenes) then,
  ) = _CopyWithImpl$Query$FeedIndexScenes$findScenes$scenes;

  factory CopyWith$Query$FeedIndexScenes$findScenes$scenes.stub(TRes res) =
      _CopyWithStubImpl$Query$FeedIndexScenes$findScenes$scenes;

  TRes call({
    String? id,
    String? title,
    int? rating100,
    int? play_count,
    DateTime? last_played_at,
    DateTime? created_at,
    DateTime? updated_at,
    bool? organized,
    Query$FeedIndexScenes$findScenes$scenes$studio? studio,
    List<Query$FeedIndexScenes$findScenes$scenes$tags>? tags,
    List<Query$FeedIndexScenes$findScenes$scenes$performers>? performers,
    List<Query$FeedIndexScenes$findScenes$scenes$scene_markers>? scene_markers,
    List<Query$FeedIndexScenes$findScenes$scenes$files>? files,
    String? $__typename,
  });
  CopyWith$Query$FeedIndexScenes$findScenes$scenes$studio<TRes> get studio;
  TRes tags(
    Iterable<Query$FeedIndexScenes$findScenes$scenes$tags> Function(
      Iterable<
        CopyWith$Query$FeedIndexScenes$findScenes$scenes$tags<
          Query$FeedIndexScenes$findScenes$scenes$tags
        >
      >,
    )
    _fn,
  );
  TRes performers(
    Iterable<Query$FeedIndexScenes$findScenes$scenes$performers> Function(
      Iterable<
        CopyWith$Query$FeedIndexScenes$findScenes$scenes$performers<
          Query$FeedIndexScenes$findScenes$scenes$performers
        >
      >,
    )
    _fn,
  );
  TRes scene_markers(
    Iterable<Query$FeedIndexScenes$findScenes$scenes$scene_markers> Function(
      Iterable<
        CopyWith$Query$FeedIndexScenes$findScenes$scenes$scene_markers<
          Query$FeedIndexScenes$findScenes$scenes$scene_markers
        >
      >,
    )
    _fn,
  );
  TRes files(
    Iterable<Query$FeedIndexScenes$findScenes$scenes$files> Function(
      Iterable<
        CopyWith$Query$FeedIndexScenes$findScenes$scenes$files<
          Query$FeedIndexScenes$findScenes$scenes$files
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$FeedIndexScenes$findScenes$scenes<TRes>
    implements CopyWith$Query$FeedIndexScenes$findScenes$scenes<TRes> {
  _CopyWithImpl$Query$FeedIndexScenes$findScenes$scenes(
    this._instance,
    this._then,
  );

  final Query$FeedIndexScenes$findScenes$scenes _instance;

  final TRes Function(Query$FeedIndexScenes$findScenes$scenes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? title = _undefined,
    Object? rating100 = _undefined,
    Object? play_count = _undefined,
    Object? last_played_at = _undefined,
    Object? created_at = _undefined,
    Object? updated_at = _undefined,
    Object? organized = _undefined,
    Object? studio = _undefined,
    Object? tags = _undefined,
    Object? performers = _undefined,
    Object? scene_markers = _undefined,
    Object? files = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FeedIndexScenes$findScenes$scenes(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      title: title == _undefined ? _instance.title : (title as String?),
      rating100: rating100 == _undefined
          ? _instance.rating100
          : (rating100 as int?),
      play_count: play_count == _undefined
          ? _instance.play_count
          : (play_count as int?),
      last_played_at: last_played_at == _undefined
          ? _instance.last_played_at
          : (last_played_at as DateTime?),
      created_at: created_at == _undefined || created_at == null
          ? _instance.created_at
          : (created_at as DateTime),
      updated_at: updated_at == _undefined || updated_at == null
          ? _instance.updated_at
          : (updated_at as DateTime),
      organized: organized == _undefined || organized == null
          ? _instance.organized
          : (organized as bool),
      studio: studio == _undefined
          ? _instance.studio
          : (studio as Query$FeedIndexScenes$findScenes$scenes$studio?),
      tags: tags == _undefined || tags == null
          ? _instance.tags
          : (tags as List<Query$FeedIndexScenes$findScenes$scenes$tags>),
      performers: performers == _undefined || performers == null
          ? _instance.performers
          : (performers
                as List<Query$FeedIndexScenes$findScenes$scenes$performers>),
      scene_markers: scene_markers == _undefined || scene_markers == null
          ? _instance.scene_markers
          : (scene_markers
                as List<Query$FeedIndexScenes$findScenes$scenes$scene_markers>),
      files: files == _undefined || files == null
          ? _instance.files
          : (files as List<Query$FeedIndexScenes$findScenes$scenes$files>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$FeedIndexScenes$findScenes$scenes$studio<TRes> get studio {
    final local$studio = _instance.studio;
    return local$studio == null
        ? CopyWith$Query$FeedIndexScenes$findScenes$scenes$studio.stub(
            _then(_instance),
          )
        : CopyWith$Query$FeedIndexScenes$findScenes$scenes$studio(
            local$studio,
            (e) => call(studio: e),
          );
  }

  TRes tags(
    Iterable<Query$FeedIndexScenes$findScenes$scenes$tags> Function(
      Iterable<
        CopyWith$Query$FeedIndexScenes$findScenes$scenes$tags<
          Query$FeedIndexScenes$findScenes$scenes$tags
        >
      >,
    )
    _fn,
  ) => call(
    tags: _fn(
      _instance.tags.map(
        (e) =>
            CopyWith$Query$FeedIndexScenes$findScenes$scenes$tags(e, (i) => i),
      ),
    ).toList(),
  );

  TRes performers(
    Iterable<Query$FeedIndexScenes$findScenes$scenes$performers> Function(
      Iterable<
        CopyWith$Query$FeedIndexScenes$findScenes$scenes$performers<
          Query$FeedIndexScenes$findScenes$scenes$performers
        >
      >,
    )
    _fn,
  ) => call(
    performers: _fn(
      _instance.performers.map(
        (e) => CopyWith$Query$FeedIndexScenes$findScenes$scenes$performers(
          e,
          (i) => i,
        ),
      ),
    ).toList(),
  );

  TRes scene_markers(
    Iterable<Query$FeedIndexScenes$findScenes$scenes$scene_markers> Function(
      Iterable<
        CopyWith$Query$FeedIndexScenes$findScenes$scenes$scene_markers<
          Query$FeedIndexScenes$findScenes$scenes$scene_markers
        >
      >,
    )
    _fn,
  ) => call(
    scene_markers: _fn(
      _instance.scene_markers.map(
        (e) => CopyWith$Query$FeedIndexScenes$findScenes$scenes$scene_markers(
          e,
          (i) => i,
        ),
      ),
    ).toList(),
  );

  TRes files(
    Iterable<Query$FeedIndexScenes$findScenes$scenes$files> Function(
      Iterable<
        CopyWith$Query$FeedIndexScenes$findScenes$scenes$files<
          Query$FeedIndexScenes$findScenes$scenes$files
        >
      >,
    )
    _fn,
  ) => call(
    files: _fn(
      _instance.files.map(
        (e) =>
            CopyWith$Query$FeedIndexScenes$findScenes$scenes$files(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$FeedIndexScenes$findScenes$scenes<TRes>
    implements CopyWith$Query$FeedIndexScenes$findScenes$scenes<TRes> {
  _CopyWithStubImpl$Query$FeedIndexScenes$findScenes$scenes(this._res);

  TRes _res;

  call({
    String? id,
    String? title,
    int? rating100,
    int? play_count,
    DateTime? last_played_at,
    DateTime? created_at,
    DateTime? updated_at,
    bool? organized,
    Query$FeedIndexScenes$findScenes$scenes$studio? studio,
    List<Query$FeedIndexScenes$findScenes$scenes$tags>? tags,
    List<Query$FeedIndexScenes$findScenes$scenes$performers>? performers,
    List<Query$FeedIndexScenes$findScenes$scenes$scene_markers>? scene_markers,
    List<Query$FeedIndexScenes$findScenes$scenes$files>? files,
    String? $__typename,
  }) => _res;

  CopyWith$Query$FeedIndexScenes$findScenes$scenes$studio<TRes> get studio =>
      CopyWith$Query$FeedIndexScenes$findScenes$scenes$studio.stub(_res);

  tags(_fn) => _res;

  performers(_fn) => _res;

  scene_markers(_fn) => _res;

  files(_fn) => _res;
}

class Query$FeedIndexScenes$findScenes$scenes$studio {
  Query$FeedIndexScenes$findScenes$scenes$studio({
    required this.id,
    required this.name,
    this.$__typename = 'Studio',
  });

  factory Query$FeedIndexScenes$findScenes$scenes$studio.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    return Query$FeedIndexScenes$findScenes$scenes$studio(
      id: (l$id as String),
      name: (l$name as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String name;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$name = name;
    _resultData['name'] = l$name;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$name = name;
    final l$$__typename = $__typename;
    return Object.hashAll([l$id, l$name, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FeedIndexScenes$findScenes$scenes$studio ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$name = name;
    final lOther$name = other.name;
    if (l$name != lOther$name) {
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

extension UtilityExtension$Query$FeedIndexScenes$findScenes$scenes$studio
    on Query$FeedIndexScenes$findScenes$scenes$studio {
  CopyWith$Query$FeedIndexScenes$findScenes$scenes$studio<
    Query$FeedIndexScenes$findScenes$scenes$studio
  >
  get copyWith =>
      CopyWith$Query$FeedIndexScenes$findScenes$scenes$studio(this, (i) => i);
}

abstract class CopyWith$Query$FeedIndexScenes$findScenes$scenes$studio<TRes> {
  factory CopyWith$Query$FeedIndexScenes$findScenes$scenes$studio(
    Query$FeedIndexScenes$findScenes$scenes$studio instance,
    TRes Function(Query$FeedIndexScenes$findScenes$scenes$studio) then,
  ) = _CopyWithImpl$Query$FeedIndexScenes$findScenes$scenes$studio;

  factory CopyWith$Query$FeedIndexScenes$findScenes$scenes$studio.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$FeedIndexScenes$findScenes$scenes$studio;

  TRes call({String? id, String? name, String? $__typename});
}

class _CopyWithImpl$Query$FeedIndexScenes$findScenes$scenes$studio<TRes>
    implements CopyWith$Query$FeedIndexScenes$findScenes$scenes$studio<TRes> {
  _CopyWithImpl$Query$FeedIndexScenes$findScenes$scenes$studio(
    this._instance,
    this._then,
  );

  final Query$FeedIndexScenes$findScenes$scenes$studio _instance;

  final TRes Function(Query$FeedIndexScenes$findScenes$scenes$studio) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FeedIndexScenes$findScenes$scenes$studio(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      name: name == _undefined || name == null
          ? _instance.name
          : (name as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$FeedIndexScenes$findScenes$scenes$studio<TRes>
    implements CopyWith$Query$FeedIndexScenes$findScenes$scenes$studio<TRes> {
  _CopyWithStubImpl$Query$FeedIndexScenes$findScenes$scenes$studio(this._res);

  TRes _res;

  call({String? id, String? name, String? $__typename}) => _res;
}

class Query$FeedIndexScenes$findScenes$scenes$tags {
  Query$FeedIndexScenes$findScenes$scenes$tags({
    required this.id,
    this.$__typename = 'Tag',
  });

  factory Query$FeedIndexScenes$findScenes$scenes$tags.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Query$FeedIndexScenes$findScenes$scenes$tags(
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
    if (other is! Query$FeedIndexScenes$findScenes$scenes$tags ||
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

extension UtilityExtension$Query$FeedIndexScenes$findScenes$scenes$tags
    on Query$FeedIndexScenes$findScenes$scenes$tags {
  CopyWith$Query$FeedIndexScenes$findScenes$scenes$tags<
    Query$FeedIndexScenes$findScenes$scenes$tags
  >
  get copyWith =>
      CopyWith$Query$FeedIndexScenes$findScenes$scenes$tags(this, (i) => i);
}

abstract class CopyWith$Query$FeedIndexScenes$findScenes$scenes$tags<TRes> {
  factory CopyWith$Query$FeedIndexScenes$findScenes$scenes$tags(
    Query$FeedIndexScenes$findScenes$scenes$tags instance,
    TRes Function(Query$FeedIndexScenes$findScenes$scenes$tags) then,
  ) = _CopyWithImpl$Query$FeedIndexScenes$findScenes$scenes$tags;

  factory CopyWith$Query$FeedIndexScenes$findScenes$scenes$tags.stub(TRes res) =
      _CopyWithStubImpl$Query$FeedIndexScenes$findScenes$scenes$tags;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Query$FeedIndexScenes$findScenes$scenes$tags<TRes>
    implements CopyWith$Query$FeedIndexScenes$findScenes$scenes$tags<TRes> {
  _CopyWithImpl$Query$FeedIndexScenes$findScenes$scenes$tags(
    this._instance,
    this._then,
  );

  final Query$FeedIndexScenes$findScenes$scenes$tags _instance;

  final TRes Function(Query$FeedIndexScenes$findScenes$scenes$tags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$FeedIndexScenes$findScenes$scenes$tags(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Query$FeedIndexScenes$findScenes$scenes$tags<TRes>
    implements CopyWith$Query$FeedIndexScenes$findScenes$scenes$tags<TRes> {
  _CopyWithStubImpl$Query$FeedIndexScenes$findScenes$scenes$tags(this._res);

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}

class Query$FeedIndexScenes$findScenes$scenes$performers {
  Query$FeedIndexScenes$findScenes$scenes$performers({
    required this.id,
    this.$__typename = 'Performer',
  });

  factory Query$FeedIndexScenes$findScenes$scenes$performers.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Query$FeedIndexScenes$findScenes$scenes$performers(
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
    if (other is! Query$FeedIndexScenes$findScenes$scenes$performers ||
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

extension UtilityExtension$Query$FeedIndexScenes$findScenes$scenes$performers
    on Query$FeedIndexScenes$findScenes$scenes$performers {
  CopyWith$Query$FeedIndexScenes$findScenes$scenes$performers<
    Query$FeedIndexScenes$findScenes$scenes$performers
  >
  get copyWith => CopyWith$Query$FeedIndexScenes$findScenes$scenes$performers(
    this,
    (i) => i,
  );
}

abstract class CopyWith$Query$FeedIndexScenes$findScenes$scenes$performers<
  TRes
> {
  factory CopyWith$Query$FeedIndexScenes$findScenes$scenes$performers(
    Query$FeedIndexScenes$findScenes$scenes$performers instance,
    TRes Function(Query$FeedIndexScenes$findScenes$scenes$performers) then,
  ) = _CopyWithImpl$Query$FeedIndexScenes$findScenes$scenes$performers;

  factory CopyWith$Query$FeedIndexScenes$findScenes$scenes$performers.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$FeedIndexScenes$findScenes$scenes$performers;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Query$FeedIndexScenes$findScenes$scenes$performers<TRes>
    implements
        CopyWith$Query$FeedIndexScenes$findScenes$scenes$performers<TRes> {
  _CopyWithImpl$Query$FeedIndexScenes$findScenes$scenes$performers(
    this._instance,
    this._then,
  );

  final Query$FeedIndexScenes$findScenes$scenes$performers _instance;

  final TRes Function(Query$FeedIndexScenes$findScenes$scenes$performers) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$FeedIndexScenes$findScenes$scenes$performers(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Query$FeedIndexScenes$findScenes$scenes$performers<TRes>
    implements
        CopyWith$Query$FeedIndexScenes$findScenes$scenes$performers<TRes> {
  _CopyWithStubImpl$Query$FeedIndexScenes$findScenes$scenes$performers(
    this._res,
  );

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}

class Query$FeedIndexScenes$findScenes$scenes$scene_markers {
  Query$FeedIndexScenes$findScenes$scenes$scene_markers({
    required this.id,
    this.$__typename = 'SceneMarker',
  });

  factory Query$FeedIndexScenes$findScenes$scenes$scene_markers.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Query$FeedIndexScenes$findScenes$scenes$scene_markers(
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
    if (other is! Query$FeedIndexScenes$findScenes$scenes$scene_markers ||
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

extension UtilityExtension$Query$FeedIndexScenes$findScenes$scenes$scene_markers
    on Query$FeedIndexScenes$findScenes$scenes$scene_markers {
  CopyWith$Query$FeedIndexScenes$findScenes$scenes$scene_markers<
    Query$FeedIndexScenes$findScenes$scenes$scene_markers
  >
  get copyWith =>
      CopyWith$Query$FeedIndexScenes$findScenes$scenes$scene_markers(
        this,
        (i) => i,
      );
}

abstract class CopyWith$Query$FeedIndexScenes$findScenes$scenes$scene_markers<
  TRes
> {
  factory CopyWith$Query$FeedIndexScenes$findScenes$scenes$scene_markers(
    Query$FeedIndexScenes$findScenes$scenes$scene_markers instance,
    TRes Function(Query$FeedIndexScenes$findScenes$scenes$scene_markers) then,
  ) = _CopyWithImpl$Query$FeedIndexScenes$findScenes$scenes$scene_markers;

  factory CopyWith$Query$FeedIndexScenes$findScenes$scenes$scene_markers.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$FeedIndexScenes$findScenes$scenes$scene_markers;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Query$FeedIndexScenes$findScenes$scenes$scene_markers<TRes>
    implements
        CopyWith$Query$FeedIndexScenes$findScenes$scenes$scene_markers<TRes> {
  _CopyWithImpl$Query$FeedIndexScenes$findScenes$scenes$scene_markers(
    this._instance,
    this._then,
  );

  final Query$FeedIndexScenes$findScenes$scenes$scene_markers _instance;

  final TRes Function(Query$FeedIndexScenes$findScenes$scenes$scene_markers)
  _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$FeedIndexScenes$findScenes$scenes$scene_markers(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Query$FeedIndexScenes$findScenes$scenes$scene_markers<
  TRes
>
    implements
        CopyWith$Query$FeedIndexScenes$findScenes$scenes$scene_markers<TRes> {
  _CopyWithStubImpl$Query$FeedIndexScenes$findScenes$scenes$scene_markers(
    this._res,
  );

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}

class Query$FeedIndexScenes$findScenes$scenes$files {
  Query$FeedIndexScenes$findScenes$scenes$files({
    required this.duration,
    required this.path,
    this.$__typename = 'VideoFile',
  });

  factory Query$FeedIndexScenes$findScenes$scenes$files.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$duration = json['duration'];
    final l$path = json['path'];
    final l$$__typename = json['__typename'];
    return Query$FeedIndexScenes$findScenes$scenes$files(
      duration: (l$duration as num).toDouble(),
      path: (l$path as String),
      $__typename: (l$$__typename as String),
    );
  }

  final double duration;

  final String path;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$duration = duration;
    _resultData['duration'] = l$duration;
    final l$path = path;
    _resultData['path'] = l$path;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$duration = duration;
    final l$path = path;
    final l$$__typename = $__typename;
    return Object.hashAll([l$duration, l$path, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FeedIndexScenes$findScenes$scenes$files ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$duration = duration;
    final lOther$duration = other.duration;
    if (l$duration != lOther$duration) {
      return false;
    }
    final l$path = path;
    final lOther$path = other.path;
    if (l$path != lOther$path) {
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

extension UtilityExtension$Query$FeedIndexScenes$findScenes$scenes$files
    on Query$FeedIndexScenes$findScenes$scenes$files {
  CopyWith$Query$FeedIndexScenes$findScenes$scenes$files<
    Query$FeedIndexScenes$findScenes$scenes$files
  >
  get copyWith =>
      CopyWith$Query$FeedIndexScenes$findScenes$scenes$files(this, (i) => i);
}

abstract class CopyWith$Query$FeedIndexScenes$findScenes$scenes$files<TRes> {
  factory CopyWith$Query$FeedIndexScenes$findScenes$scenes$files(
    Query$FeedIndexScenes$findScenes$scenes$files instance,
    TRes Function(Query$FeedIndexScenes$findScenes$scenes$files) then,
  ) = _CopyWithImpl$Query$FeedIndexScenes$findScenes$scenes$files;

  factory CopyWith$Query$FeedIndexScenes$findScenes$scenes$files.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$FeedIndexScenes$findScenes$scenes$files;

  TRes call({double? duration, String? path, String? $__typename});
}

class _CopyWithImpl$Query$FeedIndexScenes$findScenes$scenes$files<TRes>
    implements CopyWith$Query$FeedIndexScenes$findScenes$scenes$files<TRes> {
  _CopyWithImpl$Query$FeedIndexScenes$findScenes$scenes$files(
    this._instance,
    this._then,
  );

  final Query$FeedIndexScenes$findScenes$scenes$files _instance;

  final TRes Function(Query$FeedIndexScenes$findScenes$scenes$files) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? duration = _undefined,
    Object? path = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FeedIndexScenes$findScenes$scenes$files(
      duration: duration == _undefined || duration == null
          ? _instance.duration
          : (duration as double),
      path: path == _undefined || path == null
          ? _instance.path
          : (path as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$FeedIndexScenes$findScenes$scenes$files<TRes>
    implements CopyWith$Query$FeedIndexScenes$findScenes$scenes$files<TRes> {
  _CopyWithStubImpl$Query$FeedIndexScenes$findScenes$scenes$files(this._res);

  TRes _res;

  call({double? duration, String? path, String? $__typename}) => _res;
}

class Variables$Query$FeedIndexGalleries {
  factory Variables$Query$FeedIndexGalleries({
    Input$FindFilterType? filter,
    Input$GalleryFilterType? gallery_filter,
    List<String>? ids,
  }) => Variables$Query$FeedIndexGalleries._({
    if (filter != null) r'filter': filter,
    if (gallery_filter != null) r'gallery_filter': gallery_filter,
    if (ids != null) r'ids': ids,
  });

  Variables$Query$FeedIndexGalleries._(this._$data);

  factory Variables$Query$FeedIndexGalleries.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('filter')) {
      final l$filter = data['filter'];
      result$data['filter'] = l$filter == null
          ? null
          : Input$FindFilterType.fromJson((l$filter as Map<String, dynamic>));
    }
    if (data.containsKey('gallery_filter')) {
      final l$gallery_filter = data['gallery_filter'];
      result$data['gallery_filter'] = l$gallery_filter == null
          ? null
          : Input$GalleryFilterType.fromJson(
              (l$gallery_filter as Map<String, dynamic>),
            );
    }
    if (data.containsKey('ids')) {
      final l$ids = data['ids'];
      result$data['ids'] = (l$ids as List<dynamic>?)
          ?.map((e) => (e as String))
          .toList();
    }
    return Variables$Query$FeedIndexGalleries._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$FindFilterType? get filter =>
      (_$data['filter'] as Input$FindFilterType?);

  Input$GalleryFilterType? get gallery_filter =>
      (_$data['gallery_filter'] as Input$GalleryFilterType?);

  List<String>? get ids => (_$data['ids'] as List<String>?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('filter')) {
      final l$filter = filter;
      result$data['filter'] = l$filter?.toJson();
    }
    if (_$data.containsKey('gallery_filter')) {
      final l$gallery_filter = gallery_filter;
      result$data['gallery_filter'] = l$gallery_filter?.toJson();
    }
    if (_$data.containsKey('ids')) {
      final l$ids = ids;
      result$data['ids'] = l$ids?.map((e) => e).toList();
    }
    return result$data;
  }

  CopyWith$Variables$Query$FeedIndexGalleries<
    Variables$Query$FeedIndexGalleries
  >
  get copyWith => CopyWith$Variables$Query$FeedIndexGalleries(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$FeedIndexGalleries ||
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
    final l$gallery_filter = gallery_filter;
    final lOther$gallery_filter = other.gallery_filter;
    if (_$data.containsKey('gallery_filter') !=
        other._$data.containsKey('gallery_filter')) {
      return false;
    }
    if (l$gallery_filter != lOther$gallery_filter) {
      return false;
    }
    final l$ids = ids;
    final lOther$ids = other.ids;
    if (_$data.containsKey('ids') != other._$data.containsKey('ids')) {
      return false;
    }
    if (l$ids != null && lOther$ids != null) {
      if (l$ids.length != lOther$ids.length) {
        return false;
      }
      for (int i = 0; i < l$ids.length; i++) {
        final l$ids$entry = l$ids[i];
        final lOther$ids$entry = lOther$ids[i];
        if (l$ids$entry != lOther$ids$entry) {
          return false;
        }
      }
    } else if (l$ids != lOther$ids) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$filter = filter;
    final l$gallery_filter = gallery_filter;
    final l$ids = ids;
    return Object.hashAll([
      _$data.containsKey('filter') ? l$filter : const {},
      _$data.containsKey('gallery_filter') ? l$gallery_filter : const {},
      _$data.containsKey('ids')
          ? l$ids == null
                ? null
                : Object.hashAll(l$ids.map((v) => v))
          : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$FeedIndexGalleries<TRes> {
  factory CopyWith$Variables$Query$FeedIndexGalleries(
    Variables$Query$FeedIndexGalleries instance,
    TRes Function(Variables$Query$FeedIndexGalleries) then,
  ) = _CopyWithImpl$Variables$Query$FeedIndexGalleries;

  factory CopyWith$Variables$Query$FeedIndexGalleries.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$FeedIndexGalleries;

  TRes call({
    Input$FindFilterType? filter,
    Input$GalleryFilterType? gallery_filter,
    List<String>? ids,
  });
}

class _CopyWithImpl$Variables$Query$FeedIndexGalleries<TRes>
    implements CopyWith$Variables$Query$FeedIndexGalleries<TRes> {
  _CopyWithImpl$Variables$Query$FeedIndexGalleries(this._instance, this._then);

  final Variables$Query$FeedIndexGalleries _instance;

  final TRes Function(Variables$Query$FeedIndexGalleries) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? filter = _undefined,
    Object? gallery_filter = _undefined,
    Object? ids = _undefined,
  }) => _then(
    Variables$Query$FeedIndexGalleries._({
      ..._instance._$data,
      if (filter != _undefined) 'filter': (filter as Input$FindFilterType?),
      if (gallery_filter != _undefined)
        'gallery_filter': (gallery_filter as Input$GalleryFilterType?),
      if (ids != _undefined) 'ids': (ids as List<String>?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$FeedIndexGalleries<TRes>
    implements CopyWith$Variables$Query$FeedIndexGalleries<TRes> {
  _CopyWithStubImpl$Variables$Query$FeedIndexGalleries(this._res);

  TRes _res;

  call({
    Input$FindFilterType? filter,
    Input$GalleryFilterType? gallery_filter,
    List<String>? ids,
  }) => _res;
}

class Query$FeedIndexGalleries {
  Query$FeedIndexGalleries({
    required this.findGalleries,
    this.$__typename = 'Query',
  });

  factory Query$FeedIndexGalleries.fromJson(Map<String, dynamic> json) {
    final l$findGalleries = json['findGalleries'];
    final l$$__typename = json['__typename'];
    return Query$FeedIndexGalleries(
      findGalleries: Query$FeedIndexGalleries$findGalleries.fromJson(
        (l$findGalleries as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$FeedIndexGalleries$findGalleries findGalleries;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findGalleries = findGalleries;
    _resultData['findGalleries'] = l$findGalleries.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findGalleries = findGalleries;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findGalleries, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FeedIndexGalleries ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$findGalleries = findGalleries;
    final lOther$findGalleries = other.findGalleries;
    if (l$findGalleries != lOther$findGalleries) {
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

extension UtilityExtension$Query$FeedIndexGalleries
    on Query$FeedIndexGalleries {
  CopyWith$Query$FeedIndexGalleries<Query$FeedIndexGalleries> get copyWith =>
      CopyWith$Query$FeedIndexGalleries(this, (i) => i);
}

abstract class CopyWith$Query$FeedIndexGalleries<TRes> {
  factory CopyWith$Query$FeedIndexGalleries(
    Query$FeedIndexGalleries instance,
    TRes Function(Query$FeedIndexGalleries) then,
  ) = _CopyWithImpl$Query$FeedIndexGalleries;

  factory CopyWith$Query$FeedIndexGalleries.stub(TRes res) =
      _CopyWithStubImpl$Query$FeedIndexGalleries;

  TRes call({
    Query$FeedIndexGalleries$findGalleries? findGalleries,
    String? $__typename,
  });
  CopyWith$Query$FeedIndexGalleries$findGalleries<TRes> get findGalleries;
}

class _CopyWithImpl$Query$FeedIndexGalleries<TRes>
    implements CopyWith$Query$FeedIndexGalleries<TRes> {
  _CopyWithImpl$Query$FeedIndexGalleries(this._instance, this._then);

  final Query$FeedIndexGalleries _instance;

  final TRes Function(Query$FeedIndexGalleries) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findGalleries = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FeedIndexGalleries(
      findGalleries: findGalleries == _undefined || findGalleries == null
          ? _instance.findGalleries
          : (findGalleries as Query$FeedIndexGalleries$findGalleries),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$FeedIndexGalleries$findGalleries<TRes> get findGalleries {
    final local$findGalleries = _instance.findGalleries;
    return CopyWith$Query$FeedIndexGalleries$findGalleries(
      local$findGalleries,
      (e) => call(findGalleries: e),
    );
  }
}

class _CopyWithStubImpl$Query$FeedIndexGalleries<TRes>
    implements CopyWith$Query$FeedIndexGalleries<TRes> {
  _CopyWithStubImpl$Query$FeedIndexGalleries(this._res);

  TRes _res;

  call({
    Query$FeedIndexGalleries$findGalleries? findGalleries,
    String? $__typename,
  }) => _res;

  CopyWith$Query$FeedIndexGalleries$findGalleries<TRes> get findGalleries =>
      CopyWith$Query$FeedIndexGalleries$findGalleries.stub(_res);
}

const documentNodeQueryFeedIndexGalleries = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'FeedIndexGalleries'),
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
          variable: VariableNode(name: NameNode(value: 'gallery_filter')),
          type: NamedTypeNode(
            name: NameNode(value: 'GalleryFilterType'),
            isNonNull: false,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'ids')),
          type: ListTypeNode(
            type: NamedTypeNode(name: NameNode(value: 'ID'), isNonNull: true),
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
            name: NameNode(value: 'findGalleries'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: VariableNode(name: NameNode(value: 'filter')),
              ),
              ArgumentNode(
                name: NameNode(value: 'gallery_filter'),
                value: VariableNode(name: NameNode(value: 'gallery_filter')),
              ),
              ArgumentNode(
                name: NameNode(value: 'ids'),
                value: VariableNode(name: NameNode(value: 'ids')),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'galleries'),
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
                        name: NameNode(value: 'title'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'rating100'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'created_at'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'updated_at'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'organized'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'image_count'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'studio'),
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
                              name: NameNode(value: 'name'),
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
                        name: NameNode(value: 'folder'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: SelectionSetNode(
                          selections: [
                            FieldNode(
                              name: NameNode(value: 'path'),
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
Query$FeedIndexGalleries _parserFn$Query$FeedIndexGalleries(
  Map<String, dynamic> data,
) => Query$FeedIndexGalleries.fromJson(data);
typedef OnQueryComplete$Query$FeedIndexGalleries = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$FeedIndexGalleries?,
);

class Options$Query$FeedIndexGalleries
    extends graphql.QueryOptions<Query$FeedIndexGalleries> {
  Options$Query$FeedIndexGalleries({
    String? operationName,
    Variables$Query$FeedIndexGalleries? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FeedIndexGalleries? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$FeedIndexGalleries? onComplete,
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
                 data == null ? null : _parserFn$Query$FeedIndexGalleries(data),
               ),
         onError: onError,
         document: documentNodeQueryFeedIndexGalleries,
         parserFn: _parserFn$Query$FeedIndexGalleries,
       );

  final OnQueryComplete$Query$FeedIndexGalleries? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$FeedIndexGalleries
    extends graphql.WatchQueryOptions<Query$FeedIndexGalleries> {
  WatchOptions$Query$FeedIndexGalleries({
    String? operationName,
    Variables$Query$FeedIndexGalleries? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FeedIndexGalleries? typedOptimisticResult,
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
         document: documentNodeQueryFeedIndexGalleries,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$FeedIndexGalleries,
       );
}

class FetchMoreOptions$Query$FeedIndexGalleries
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$FeedIndexGalleries({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$FeedIndexGalleries? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryFeedIndexGalleries,
       );
}

extension ClientExtension$Query$FeedIndexGalleries on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$FeedIndexGalleries>>
  query$FeedIndexGalleries([Options$Query$FeedIndexGalleries? options]) async =>
      await this.query(options ?? Options$Query$FeedIndexGalleries());

  graphql.ObservableQuery<Query$FeedIndexGalleries>
  watchQuery$FeedIndexGalleries([
    WatchOptions$Query$FeedIndexGalleries? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$FeedIndexGalleries());

  void writeQuery$FeedIndexGalleries({
    required Query$FeedIndexGalleries data,
    Variables$Query$FeedIndexGalleries? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(
        document: documentNodeQueryFeedIndexGalleries,
      ),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$FeedIndexGalleries? readQuery$FeedIndexGalleries({
    Variables$Query$FeedIndexGalleries? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryFeedIndexGalleries,
        ),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$FeedIndexGalleries.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$FeedIndexGalleries>
useQuery$FeedIndexGalleries([Options$Query$FeedIndexGalleries? options]) =>
    graphql_flutter.useQuery(options ?? Options$Query$FeedIndexGalleries());
graphql.ObservableQuery<Query$FeedIndexGalleries>
useWatchQuery$FeedIndexGalleries([
  WatchOptions$Query$FeedIndexGalleries? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$FeedIndexGalleries(),
);

class Query$FeedIndexGalleries$Widget
    extends graphql_flutter.Query<Query$FeedIndexGalleries> {
  Query$FeedIndexGalleries$Widget({
    widgets.Key? key,
    Options$Query$FeedIndexGalleries? options,
    required graphql_flutter.QueryBuilder<Query$FeedIndexGalleries> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$FeedIndexGalleries(),
         builder: builder,
       );
}

class Query$FeedIndexGalleries$findGalleries {
  Query$FeedIndexGalleries$findGalleries({
    required this.galleries,
    this.$__typename = 'FindGalleriesResultType',
  });

  factory Query$FeedIndexGalleries$findGalleries.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$galleries = json['galleries'];
    final l$$__typename = json['__typename'];
    return Query$FeedIndexGalleries$findGalleries(
      galleries: (l$galleries as List<dynamic>)
          .map(
            (e) => Query$FeedIndexGalleries$findGalleries$galleries.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Query$FeedIndexGalleries$findGalleries$galleries> galleries;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$galleries = galleries;
    _resultData['galleries'] = l$galleries.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$galleries = galleries;
    final l$$__typename = $__typename;
    return Object.hashAll([
      Object.hashAll(l$galleries.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FeedIndexGalleries$findGalleries ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$galleries = galleries;
    final lOther$galleries = other.galleries;
    if (l$galleries.length != lOther$galleries.length) {
      return false;
    }
    for (int i = 0; i < l$galleries.length; i++) {
      final l$galleries$entry = l$galleries[i];
      final lOther$galleries$entry = lOther$galleries[i];
      if (l$galleries$entry != lOther$galleries$entry) {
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

extension UtilityExtension$Query$FeedIndexGalleries$findGalleries
    on Query$FeedIndexGalleries$findGalleries {
  CopyWith$Query$FeedIndexGalleries$findGalleries<
    Query$FeedIndexGalleries$findGalleries
  >
  get copyWith =>
      CopyWith$Query$FeedIndexGalleries$findGalleries(this, (i) => i);
}

abstract class CopyWith$Query$FeedIndexGalleries$findGalleries<TRes> {
  factory CopyWith$Query$FeedIndexGalleries$findGalleries(
    Query$FeedIndexGalleries$findGalleries instance,
    TRes Function(Query$FeedIndexGalleries$findGalleries) then,
  ) = _CopyWithImpl$Query$FeedIndexGalleries$findGalleries;

  factory CopyWith$Query$FeedIndexGalleries$findGalleries.stub(TRes res) =
      _CopyWithStubImpl$Query$FeedIndexGalleries$findGalleries;

  TRes call({
    List<Query$FeedIndexGalleries$findGalleries$galleries>? galleries,
    String? $__typename,
  });
  TRes galleries(
    Iterable<Query$FeedIndexGalleries$findGalleries$galleries> Function(
      Iterable<
        CopyWith$Query$FeedIndexGalleries$findGalleries$galleries<
          Query$FeedIndexGalleries$findGalleries$galleries
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$FeedIndexGalleries$findGalleries<TRes>
    implements CopyWith$Query$FeedIndexGalleries$findGalleries<TRes> {
  _CopyWithImpl$Query$FeedIndexGalleries$findGalleries(
    this._instance,
    this._then,
  );

  final Query$FeedIndexGalleries$findGalleries _instance;

  final TRes Function(Query$FeedIndexGalleries$findGalleries) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? galleries = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FeedIndexGalleries$findGalleries(
      galleries: galleries == _undefined || galleries == null
          ? _instance.galleries
          : (galleries
                as List<Query$FeedIndexGalleries$findGalleries$galleries>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes galleries(
    Iterable<Query$FeedIndexGalleries$findGalleries$galleries> Function(
      Iterable<
        CopyWith$Query$FeedIndexGalleries$findGalleries$galleries<
          Query$FeedIndexGalleries$findGalleries$galleries
        >
      >,
    )
    _fn,
  ) => call(
    galleries: _fn(
      _instance.galleries.map(
        (e) => CopyWith$Query$FeedIndexGalleries$findGalleries$galleries(
          e,
          (i) => i,
        ),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$FeedIndexGalleries$findGalleries<TRes>
    implements CopyWith$Query$FeedIndexGalleries$findGalleries<TRes> {
  _CopyWithStubImpl$Query$FeedIndexGalleries$findGalleries(this._res);

  TRes _res;

  call({
    List<Query$FeedIndexGalleries$findGalleries$galleries>? galleries,
    String? $__typename,
  }) => _res;

  galleries(_fn) => _res;
}

class Query$FeedIndexGalleries$findGalleries$galleries {
  Query$FeedIndexGalleries$findGalleries$galleries({
    required this.id,
    this.title,
    this.rating100,
    required this.created_at,
    required this.updated_at,
    required this.organized,
    required this.image_count,
    this.studio,
    required this.tags,
    required this.performers,
    this.folder,
    this.$__typename = 'Gallery',
  });

  factory Query$FeedIndexGalleries$findGalleries$galleries.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$title = json['title'];
    final l$rating100 = json['rating100'];
    final l$created_at = json['created_at'];
    final l$updated_at = json['updated_at'];
    final l$organized = json['organized'];
    final l$image_count = json['image_count'];
    final l$studio = json['studio'];
    final l$tags = json['tags'];
    final l$performers = json['performers'];
    final l$folder = json['folder'];
    final l$$__typename = json['__typename'];
    return Query$FeedIndexGalleries$findGalleries$galleries(
      id: (l$id as String),
      title: (l$title as String?),
      rating100: (l$rating100 as int?),
      created_at: timeFromJson(l$created_at),
      updated_at: timeFromJson(l$updated_at),
      organized: (l$organized as bool),
      image_count: (l$image_count as int),
      studio: l$studio == null
          ? null
          : Query$FeedIndexGalleries$findGalleries$galleries$studio.fromJson(
              (l$studio as Map<String, dynamic>),
            ),
      tags: (l$tags as List<dynamic>)
          .map(
            (e) =>
                Query$FeedIndexGalleries$findGalleries$galleries$tags.fromJson(
                  (e as Map<String, dynamic>),
                ),
          )
          .toList(),
      performers: (l$performers as List<dynamic>)
          .map(
            (e) =>
                Query$FeedIndexGalleries$findGalleries$galleries$performers.fromJson(
                  (e as Map<String, dynamic>),
                ),
          )
          .toList(),
      folder: l$folder == null
          ? null
          : Query$FeedIndexGalleries$findGalleries$galleries$folder.fromJson(
              (l$folder as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String? title;

  final int? rating100;

  final DateTime created_at;

  final DateTime updated_at;

  final bool organized;

  final int image_count;

  final Query$FeedIndexGalleries$findGalleries$galleries$studio? studio;

  final List<Query$FeedIndexGalleries$findGalleries$galleries$tags> tags;

  final List<Query$FeedIndexGalleries$findGalleries$galleries$performers>
  performers;

  final Query$FeedIndexGalleries$findGalleries$galleries$folder? folder;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$title = title;
    _resultData['title'] = l$title;
    final l$rating100 = rating100;
    _resultData['rating100'] = l$rating100;
    final l$created_at = created_at;
    _resultData['created_at'] = timeToJson(l$created_at);
    final l$updated_at = updated_at;
    _resultData['updated_at'] = timeToJson(l$updated_at);
    final l$organized = organized;
    _resultData['organized'] = l$organized;
    final l$image_count = image_count;
    _resultData['image_count'] = l$image_count;
    final l$studio = studio;
    _resultData['studio'] = l$studio?.toJson();
    final l$tags = tags;
    _resultData['tags'] = l$tags.map((e) => e.toJson()).toList();
    final l$performers = performers;
    _resultData['performers'] = l$performers.map((e) => e.toJson()).toList();
    final l$folder = folder;
    _resultData['folder'] = l$folder?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$title = title;
    final l$rating100 = rating100;
    final l$created_at = created_at;
    final l$updated_at = updated_at;
    final l$organized = organized;
    final l$image_count = image_count;
    final l$studio = studio;
    final l$tags = tags;
    final l$performers = performers;
    final l$folder = folder;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$title,
      l$rating100,
      l$created_at,
      l$updated_at,
      l$organized,
      l$image_count,
      l$studio,
      Object.hashAll(l$tags.map((v) => v)),
      Object.hashAll(l$performers.map((v) => v)),
      l$folder,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FeedIndexGalleries$findGalleries$galleries ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$title = title;
    final lOther$title = other.title;
    if (l$title != lOther$title) {
      return false;
    }
    final l$rating100 = rating100;
    final lOther$rating100 = other.rating100;
    if (l$rating100 != lOther$rating100) {
      return false;
    }
    final l$created_at = created_at;
    final lOther$created_at = other.created_at;
    if (l$created_at != lOther$created_at) {
      return false;
    }
    final l$updated_at = updated_at;
    final lOther$updated_at = other.updated_at;
    if (l$updated_at != lOther$updated_at) {
      return false;
    }
    final l$organized = organized;
    final lOther$organized = other.organized;
    if (l$organized != lOther$organized) {
      return false;
    }
    final l$image_count = image_count;
    final lOther$image_count = other.image_count;
    if (l$image_count != lOther$image_count) {
      return false;
    }
    final l$studio = studio;
    final lOther$studio = other.studio;
    if (l$studio != lOther$studio) {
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
    final l$folder = folder;
    final lOther$folder = other.folder;
    if (l$folder != lOther$folder) {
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

extension UtilityExtension$Query$FeedIndexGalleries$findGalleries$galleries
    on Query$FeedIndexGalleries$findGalleries$galleries {
  CopyWith$Query$FeedIndexGalleries$findGalleries$galleries<
    Query$FeedIndexGalleries$findGalleries$galleries
  >
  get copyWith =>
      CopyWith$Query$FeedIndexGalleries$findGalleries$galleries(this, (i) => i);
}

abstract class CopyWith$Query$FeedIndexGalleries$findGalleries$galleries<TRes> {
  factory CopyWith$Query$FeedIndexGalleries$findGalleries$galleries(
    Query$FeedIndexGalleries$findGalleries$galleries instance,
    TRes Function(Query$FeedIndexGalleries$findGalleries$galleries) then,
  ) = _CopyWithImpl$Query$FeedIndexGalleries$findGalleries$galleries;

  factory CopyWith$Query$FeedIndexGalleries$findGalleries$galleries.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$FeedIndexGalleries$findGalleries$galleries;

  TRes call({
    String? id,
    String? title,
    int? rating100,
    DateTime? created_at,
    DateTime? updated_at,
    bool? organized,
    int? image_count,
    Query$FeedIndexGalleries$findGalleries$galleries$studio? studio,
    List<Query$FeedIndexGalleries$findGalleries$galleries$tags>? tags,
    List<Query$FeedIndexGalleries$findGalleries$galleries$performers>?
    performers,
    Query$FeedIndexGalleries$findGalleries$galleries$folder? folder,
    String? $__typename,
  });
  CopyWith$Query$FeedIndexGalleries$findGalleries$galleries$studio<TRes>
  get studio;
  TRes tags(
    Iterable<Query$FeedIndexGalleries$findGalleries$galleries$tags> Function(
      Iterable<
        CopyWith$Query$FeedIndexGalleries$findGalleries$galleries$tags<
          Query$FeedIndexGalleries$findGalleries$galleries$tags
        >
      >,
    )
    _fn,
  );
  TRes performers(
    Iterable<Query$FeedIndexGalleries$findGalleries$galleries$performers>
    Function(
      Iterable<
        CopyWith$Query$FeedIndexGalleries$findGalleries$galleries$performers<
          Query$FeedIndexGalleries$findGalleries$galleries$performers
        >
      >,
    )
    _fn,
  );
  CopyWith$Query$FeedIndexGalleries$findGalleries$galleries$folder<TRes>
  get folder;
}

class _CopyWithImpl$Query$FeedIndexGalleries$findGalleries$galleries<TRes>
    implements CopyWith$Query$FeedIndexGalleries$findGalleries$galleries<TRes> {
  _CopyWithImpl$Query$FeedIndexGalleries$findGalleries$galleries(
    this._instance,
    this._then,
  );

  final Query$FeedIndexGalleries$findGalleries$galleries _instance;

  final TRes Function(Query$FeedIndexGalleries$findGalleries$galleries) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? title = _undefined,
    Object? rating100 = _undefined,
    Object? created_at = _undefined,
    Object? updated_at = _undefined,
    Object? organized = _undefined,
    Object? image_count = _undefined,
    Object? studio = _undefined,
    Object? tags = _undefined,
    Object? performers = _undefined,
    Object? folder = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FeedIndexGalleries$findGalleries$galleries(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      title: title == _undefined ? _instance.title : (title as String?),
      rating100: rating100 == _undefined
          ? _instance.rating100
          : (rating100 as int?),
      created_at: created_at == _undefined || created_at == null
          ? _instance.created_at
          : (created_at as DateTime),
      updated_at: updated_at == _undefined || updated_at == null
          ? _instance.updated_at
          : (updated_at as DateTime),
      organized: organized == _undefined || organized == null
          ? _instance.organized
          : (organized as bool),
      image_count: image_count == _undefined || image_count == null
          ? _instance.image_count
          : (image_count as int),
      studio: studio == _undefined
          ? _instance.studio
          : (studio
                as Query$FeedIndexGalleries$findGalleries$galleries$studio?),
      tags: tags == _undefined || tags == null
          ? _instance.tags
          : (tags
                as List<Query$FeedIndexGalleries$findGalleries$galleries$tags>),
      performers: performers == _undefined || performers == null
          ? _instance.performers
          : (performers
                as List<
                  Query$FeedIndexGalleries$findGalleries$galleries$performers
                >),
      folder: folder == _undefined
          ? _instance.folder
          : (folder
                as Query$FeedIndexGalleries$findGalleries$galleries$folder?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$FeedIndexGalleries$findGalleries$galleries$studio<TRes>
  get studio {
    final local$studio = _instance.studio;
    return local$studio == null
        ? CopyWith$Query$FeedIndexGalleries$findGalleries$galleries$studio.stub(
            _then(_instance),
          )
        : CopyWith$Query$FeedIndexGalleries$findGalleries$galleries$studio(
            local$studio,
            (e) => call(studio: e),
          );
  }

  TRes tags(
    Iterable<Query$FeedIndexGalleries$findGalleries$galleries$tags> Function(
      Iterable<
        CopyWith$Query$FeedIndexGalleries$findGalleries$galleries$tags<
          Query$FeedIndexGalleries$findGalleries$galleries$tags
        >
      >,
    )
    _fn,
  ) => call(
    tags: _fn(
      _instance.tags.map(
        (e) => CopyWith$Query$FeedIndexGalleries$findGalleries$galleries$tags(
          e,
          (i) => i,
        ),
      ),
    ).toList(),
  );

  TRes performers(
    Iterable<Query$FeedIndexGalleries$findGalleries$galleries$performers>
    Function(
      Iterable<
        CopyWith$Query$FeedIndexGalleries$findGalleries$galleries$performers<
          Query$FeedIndexGalleries$findGalleries$galleries$performers
        >
      >,
    )
    _fn,
  ) => call(
    performers: _fn(
      _instance.performers.map(
        (e) =>
            CopyWith$Query$FeedIndexGalleries$findGalleries$galleries$performers(
              e,
              (i) => i,
            ),
      ),
    ).toList(),
  );

  CopyWith$Query$FeedIndexGalleries$findGalleries$galleries$folder<TRes>
  get folder {
    final local$folder = _instance.folder;
    return local$folder == null
        ? CopyWith$Query$FeedIndexGalleries$findGalleries$galleries$folder.stub(
            _then(_instance),
          )
        : CopyWith$Query$FeedIndexGalleries$findGalleries$galleries$folder(
            local$folder,
            (e) => call(folder: e),
          );
  }
}

class _CopyWithStubImpl$Query$FeedIndexGalleries$findGalleries$galleries<TRes>
    implements CopyWith$Query$FeedIndexGalleries$findGalleries$galleries<TRes> {
  _CopyWithStubImpl$Query$FeedIndexGalleries$findGalleries$galleries(this._res);

  TRes _res;

  call({
    String? id,
    String? title,
    int? rating100,
    DateTime? created_at,
    DateTime? updated_at,
    bool? organized,
    int? image_count,
    Query$FeedIndexGalleries$findGalleries$galleries$studio? studio,
    List<Query$FeedIndexGalleries$findGalleries$galleries$tags>? tags,
    List<Query$FeedIndexGalleries$findGalleries$galleries$performers>?
    performers,
    Query$FeedIndexGalleries$findGalleries$galleries$folder? folder,
    String? $__typename,
  }) => _res;

  CopyWith$Query$FeedIndexGalleries$findGalleries$galleries$studio<TRes>
  get studio =>
      CopyWith$Query$FeedIndexGalleries$findGalleries$galleries$studio.stub(
        _res,
      );

  tags(_fn) => _res;

  performers(_fn) => _res;

  CopyWith$Query$FeedIndexGalleries$findGalleries$galleries$folder<TRes>
  get folder =>
      CopyWith$Query$FeedIndexGalleries$findGalleries$galleries$folder.stub(
        _res,
      );
}

class Query$FeedIndexGalleries$findGalleries$galleries$studio {
  Query$FeedIndexGalleries$findGalleries$galleries$studio({
    required this.id,
    required this.name,
    this.$__typename = 'Studio',
  });

  factory Query$FeedIndexGalleries$findGalleries$galleries$studio.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    return Query$FeedIndexGalleries$findGalleries$galleries$studio(
      id: (l$id as String),
      name: (l$name as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String name;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$name = name;
    _resultData['name'] = l$name;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$name = name;
    final l$$__typename = $__typename;
    return Object.hashAll([l$id, l$name, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FeedIndexGalleries$findGalleries$galleries$studio ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$name = name;
    final lOther$name = other.name;
    if (l$name != lOther$name) {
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

extension UtilityExtension$Query$FeedIndexGalleries$findGalleries$galleries$studio
    on Query$FeedIndexGalleries$findGalleries$galleries$studio {
  CopyWith$Query$FeedIndexGalleries$findGalleries$galleries$studio<
    Query$FeedIndexGalleries$findGalleries$galleries$studio
  >
  get copyWith =>
      CopyWith$Query$FeedIndexGalleries$findGalleries$galleries$studio(
        this,
        (i) => i,
      );
}

abstract class CopyWith$Query$FeedIndexGalleries$findGalleries$galleries$studio<
  TRes
> {
  factory CopyWith$Query$FeedIndexGalleries$findGalleries$galleries$studio(
    Query$FeedIndexGalleries$findGalleries$galleries$studio instance,
    TRes Function(Query$FeedIndexGalleries$findGalleries$galleries$studio) then,
  ) = _CopyWithImpl$Query$FeedIndexGalleries$findGalleries$galleries$studio;

  factory CopyWith$Query$FeedIndexGalleries$findGalleries$galleries$studio.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$FeedIndexGalleries$findGalleries$galleries$studio;

  TRes call({String? id, String? name, String? $__typename});
}

class _CopyWithImpl$Query$FeedIndexGalleries$findGalleries$galleries$studio<
  TRes
>
    implements
        CopyWith$Query$FeedIndexGalleries$findGalleries$galleries$studio<TRes> {
  _CopyWithImpl$Query$FeedIndexGalleries$findGalleries$galleries$studio(
    this._instance,
    this._then,
  );

  final Query$FeedIndexGalleries$findGalleries$galleries$studio _instance;

  final TRes Function(Query$FeedIndexGalleries$findGalleries$galleries$studio)
  _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FeedIndexGalleries$findGalleries$galleries$studio(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      name: name == _undefined || name == null
          ? _instance.name
          : (name as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$FeedIndexGalleries$findGalleries$galleries$studio<
  TRes
>
    implements
        CopyWith$Query$FeedIndexGalleries$findGalleries$galleries$studio<TRes> {
  _CopyWithStubImpl$Query$FeedIndexGalleries$findGalleries$galleries$studio(
    this._res,
  );

  TRes _res;

  call({String? id, String? name, String? $__typename}) => _res;
}

class Query$FeedIndexGalleries$findGalleries$galleries$tags {
  Query$FeedIndexGalleries$findGalleries$galleries$tags({
    required this.id,
    this.$__typename = 'Tag',
  });

  factory Query$FeedIndexGalleries$findGalleries$galleries$tags.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Query$FeedIndexGalleries$findGalleries$galleries$tags(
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
    if (other is! Query$FeedIndexGalleries$findGalleries$galleries$tags ||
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

extension UtilityExtension$Query$FeedIndexGalleries$findGalleries$galleries$tags
    on Query$FeedIndexGalleries$findGalleries$galleries$tags {
  CopyWith$Query$FeedIndexGalleries$findGalleries$galleries$tags<
    Query$FeedIndexGalleries$findGalleries$galleries$tags
  >
  get copyWith =>
      CopyWith$Query$FeedIndexGalleries$findGalleries$galleries$tags(
        this,
        (i) => i,
      );
}

abstract class CopyWith$Query$FeedIndexGalleries$findGalleries$galleries$tags<
  TRes
> {
  factory CopyWith$Query$FeedIndexGalleries$findGalleries$galleries$tags(
    Query$FeedIndexGalleries$findGalleries$galleries$tags instance,
    TRes Function(Query$FeedIndexGalleries$findGalleries$galleries$tags) then,
  ) = _CopyWithImpl$Query$FeedIndexGalleries$findGalleries$galleries$tags;

  factory CopyWith$Query$FeedIndexGalleries$findGalleries$galleries$tags.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$FeedIndexGalleries$findGalleries$galleries$tags;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Query$FeedIndexGalleries$findGalleries$galleries$tags<TRes>
    implements
        CopyWith$Query$FeedIndexGalleries$findGalleries$galleries$tags<TRes> {
  _CopyWithImpl$Query$FeedIndexGalleries$findGalleries$galleries$tags(
    this._instance,
    this._then,
  );

  final Query$FeedIndexGalleries$findGalleries$galleries$tags _instance;

  final TRes Function(Query$FeedIndexGalleries$findGalleries$galleries$tags)
  _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$FeedIndexGalleries$findGalleries$galleries$tags(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Query$FeedIndexGalleries$findGalleries$galleries$tags<
  TRes
>
    implements
        CopyWith$Query$FeedIndexGalleries$findGalleries$galleries$tags<TRes> {
  _CopyWithStubImpl$Query$FeedIndexGalleries$findGalleries$galleries$tags(
    this._res,
  );

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}

class Query$FeedIndexGalleries$findGalleries$galleries$performers {
  Query$FeedIndexGalleries$findGalleries$galleries$performers({
    required this.id,
    this.$__typename = 'Performer',
  });

  factory Query$FeedIndexGalleries$findGalleries$galleries$performers.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Query$FeedIndexGalleries$findGalleries$galleries$performers(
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
    if (other is! Query$FeedIndexGalleries$findGalleries$galleries$performers ||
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

extension UtilityExtension$Query$FeedIndexGalleries$findGalleries$galleries$performers
    on Query$FeedIndexGalleries$findGalleries$galleries$performers {
  CopyWith$Query$FeedIndexGalleries$findGalleries$galleries$performers<
    Query$FeedIndexGalleries$findGalleries$galleries$performers
  >
  get copyWith =>
      CopyWith$Query$FeedIndexGalleries$findGalleries$galleries$performers(
        this,
        (i) => i,
      );
}

abstract class CopyWith$Query$FeedIndexGalleries$findGalleries$galleries$performers<
  TRes
> {
  factory CopyWith$Query$FeedIndexGalleries$findGalleries$galleries$performers(
    Query$FeedIndexGalleries$findGalleries$galleries$performers instance,
    TRes Function(Query$FeedIndexGalleries$findGalleries$galleries$performers)
    then,
  ) = _CopyWithImpl$Query$FeedIndexGalleries$findGalleries$galleries$performers;

  factory CopyWith$Query$FeedIndexGalleries$findGalleries$galleries$performers.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$FeedIndexGalleries$findGalleries$galleries$performers;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Query$FeedIndexGalleries$findGalleries$galleries$performers<
  TRes
>
    implements
        CopyWith$Query$FeedIndexGalleries$findGalleries$galleries$performers<
          TRes
        > {
  _CopyWithImpl$Query$FeedIndexGalleries$findGalleries$galleries$performers(
    this._instance,
    this._then,
  );

  final Query$FeedIndexGalleries$findGalleries$galleries$performers _instance;

  final TRes Function(
    Query$FeedIndexGalleries$findGalleries$galleries$performers,
  )
  _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$FeedIndexGalleries$findGalleries$galleries$performers(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Query$FeedIndexGalleries$findGalleries$galleries$performers<
  TRes
>
    implements
        CopyWith$Query$FeedIndexGalleries$findGalleries$galleries$performers<
          TRes
        > {
  _CopyWithStubImpl$Query$FeedIndexGalleries$findGalleries$galleries$performers(
    this._res,
  );

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}

class Query$FeedIndexGalleries$findGalleries$galleries$folder {
  Query$FeedIndexGalleries$findGalleries$galleries$folder({
    required this.path,
    this.$__typename = 'Folder',
  });

  factory Query$FeedIndexGalleries$findGalleries$galleries$folder.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$path = json['path'];
    final l$$__typename = json['__typename'];
    return Query$FeedIndexGalleries$findGalleries$galleries$folder(
      path: (l$path as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String path;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$path = path;
    _resultData['path'] = l$path;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$path = path;
    final l$$__typename = $__typename;
    return Object.hashAll([l$path, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FeedIndexGalleries$findGalleries$galleries$folder ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$path = path;
    final lOther$path = other.path;
    if (l$path != lOther$path) {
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

extension UtilityExtension$Query$FeedIndexGalleries$findGalleries$galleries$folder
    on Query$FeedIndexGalleries$findGalleries$galleries$folder {
  CopyWith$Query$FeedIndexGalleries$findGalleries$galleries$folder<
    Query$FeedIndexGalleries$findGalleries$galleries$folder
  >
  get copyWith =>
      CopyWith$Query$FeedIndexGalleries$findGalleries$galleries$folder(
        this,
        (i) => i,
      );
}

abstract class CopyWith$Query$FeedIndexGalleries$findGalleries$galleries$folder<
  TRes
> {
  factory CopyWith$Query$FeedIndexGalleries$findGalleries$galleries$folder(
    Query$FeedIndexGalleries$findGalleries$galleries$folder instance,
    TRes Function(Query$FeedIndexGalleries$findGalleries$galleries$folder) then,
  ) = _CopyWithImpl$Query$FeedIndexGalleries$findGalleries$galleries$folder;

  factory CopyWith$Query$FeedIndexGalleries$findGalleries$galleries$folder.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$FeedIndexGalleries$findGalleries$galleries$folder;

  TRes call({String? path, String? $__typename});
}

class _CopyWithImpl$Query$FeedIndexGalleries$findGalleries$galleries$folder<
  TRes
>
    implements
        CopyWith$Query$FeedIndexGalleries$findGalleries$galleries$folder<TRes> {
  _CopyWithImpl$Query$FeedIndexGalleries$findGalleries$galleries$folder(
    this._instance,
    this._then,
  );

  final Query$FeedIndexGalleries$findGalleries$galleries$folder _instance;

  final TRes Function(Query$FeedIndexGalleries$findGalleries$galleries$folder)
  _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? path = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$FeedIndexGalleries$findGalleries$galleries$folder(
          path: path == _undefined || path == null
              ? _instance.path
              : (path as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Query$FeedIndexGalleries$findGalleries$galleries$folder<
  TRes
>
    implements
        CopyWith$Query$FeedIndexGalleries$findGalleries$galleries$folder<TRes> {
  _CopyWithStubImpl$Query$FeedIndexGalleries$findGalleries$galleries$folder(
    this._res,
  );

  TRes _res;

  call({String? path, String? $__typename}) => _res;
}

class Query$FeedMaxUpdated {
  Query$FeedMaxUpdated({
    required this.findScenes,
    required this.findGalleries,
    this.$__typename = 'Query',
  });

  factory Query$FeedMaxUpdated.fromJson(Map<String, dynamic> json) {
    final l$findScenes = json['findScenes'];
    final l$findGalleries = json['findGalleries'];
    final l$$__typename = json['__typename'];
    return Query$FeedMaxUpdated(
      findScenes: Query$FeedMaxUpdated$findScenes.fromJson(
        (l$findScenes as Map<String, dynamic>),
      ),
      findGalleries: Query$FeedMaxUpdated$findGalleries.fromJson(
        (l$findGalleries as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$FeedMaxUpdated$findScenes findScenes;

  final Query$FeedMaxUpdated$findGalleries findGalleries;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findScenes = findScenes;
    _resultData['findScenes'] = l$findScenes.toJson();
    final l$findGalleries = findGalleries;
    _resultData['findGalleries'] = l$findGalleries.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findScenes = findScenes;
    final l$findGalleries = findGalleries;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findScenes, l$findGalleries, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FeedMaxUpdated || runtimeType != other.runtimeType) {
      return false;
    }
    final l$findScenes = findScenes;
    final lOther$findScenes = other.findScenes;
    if (l$findScenes != lOther$findScenes) {
      return false;
    }
    final l$findGalleries = findGalleries;
    final lOther$findGalleries = other.findGalleries;
    if (l$findGalleries != lOther$findGalleries) {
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

extension UtilityExtension$Query$FeedMaxUpdated on Query$FeedMaxUpdated {
  CopyWith$Query$FeedMaxUpdated<Query$FeedMaxUpdated> get copyWith =>
      CopyWith$Query$FeedMaxUpdated(this, (i) => i);
}

abstract class CopyWith$Query$FeedMaxUpdated<TRes> {
  factory CopyWith$Query$FeedMaxUpdated(
    Query$FeedMaxUpdated instance,
    TRes Function(Query$FeedMaxUpdated) then,
  ) = _CopyWithImpl$Query$FeedMaxUpdated;

  factory CopyWith$Query$FeedMaxUpdated.stub(TRes res) =
      _CopyWithStubImpl$Query$FeedMaxUpdated;

  TRes call({
    Query$FeedMaxUpdated$findScenes? findScenes,
    Query$FeedMaxUpdated$findGalleries? findGalleries,
    String? $__typename,
  });
  CopyWith$Query$FeedMaxUpdated$findScenes<TRes> get findScenes;
  CopyWith$Query$FeedMaxUpdated$findGalleries<TRes> get findGalleries;
}

class _CopyWithImpl$Query$FeedMaxUpdated<TRes>
    implements CopyWith$Query$FeedMaxUpdated<TRes> {
  _CopyWithImpl$Query$FeedMaxUpdated(this._instance, this._then);

  final Query$FeedMaxUpdated _instance;

  final TRes Function(Query$FeedMaxUpdated) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findScenes = _undefined,
    Object? findGalleries = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FeedMaxUpdated(
      findScenes: findScenes == _undefined || findScenes == null
          ? _instance.findScenes
          : (findScenes as Query$FeedMaxUpdated$findScenes),
      findGalleries: findGalleries == _undefined || findGalleries == null
          ? _instance.findGalleries
          : (findGalleries as Query$FeedMaxUpdated$findGalleries),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$FeedMaxUpdated$findScenes<TRes> get findScenes {
    final local$findScenes = _instance.findScenes;
    return CopyWith$Query$FeedMaxUpdated$findScenes(
      local$findScenes,
      (e) => call(findScenes: e),
    );
  }

  CopyWith$Query$FeedMaxUpdated$findGalleries<TRes> get findGalleries {
    final local$findGalleries = _instance.findGalleries;
    return CopyWith$Query$FeedMaxUpdated$findGalleries(
      local$findGalleries,
      (e) => call(findGalleries: e),
    );
  }
}

class _CopyWithStubImpl$Query$FeedMaxUpdated<TRes>
    implements CopyWith$Query$FeedMaxUpdated<TRes> {
  _CopyWithStubImpl$Query$FeedMaxUpdated(this._res);

  TRes _res;

  call({
    Query$FeedMaxUpdated$findScenes? findScenes,
    Query$FeedMaxUpdated$findGalleries? findGalleries,
    String? $__typename,
  }) => _res;

  CopyWith$Query$FeedMaxUpdated$findScenes<TRes> get findScenes =>
      CopyWith$Query$FeedMaxUpdated$findScenes.stub(_res);

  CopyWith$Query$FeedMaxUpdated$findGalleries<TRes> get findGalleries =>
      CopyWith$Query$FeedMaxUpdated$findGalleries.stub(_res);
}

const documentNodeQueryFeedMaxUpdated = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'FeedMaxUpdated'),
      variableDefinitions: [],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'findScenes'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: ObjectValueNode(
                  fields: [
                    ObjectFieldNode(
                      name: NameNode(value: 'per_page'),
                      value: IntValueNode(value: '1'),
                    ),
                    ObjectFieldNode(
                      name: NameNode(value: 'sort'),
                      value: StringValueNode(
                        value: 'updated_at',
                        isBlock: false,
                      ),
                    ),
                    ObjectFieldNode(
                      name: NameNode(value: 'direction'),
                      value: EnumValueNode(name: NameNode(value: 'DESC')),
                    ),
                  ],
                ),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'scenes'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FieldNode(
                        name: NameNode(value: 'updated_at'),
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
            name: NameNode(value: 'findGalleries'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: ObjectValueNode(
                  fields: [
                    ObjectFieldNode(
                      name: NameNode(value: 'per_page'),
                      value: IntValueNode(value: '1'),
                    ),
                    ObjectFieldNode(
                      name: NameNode(value: 'sort'),
                      value: StringValueNode(
                        value: 'updated_at',
                        isBlock: false,
                      ),
                    ),
                    ObjectFieldNode(
                      name: NameNode(value: 'direction'),
                      value: EnumValueNode(name: NameNode(value: 'DESC')),
                    ),
                  ],
                ),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'galleries'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FieldNode(
                        name: NameNode(value: 'updated_at'),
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
Query$FeedMaxUpdated _parserFn$Query$FeedMaxUpdated(
  Map<String, dynamic> data,
) => Query$FeedMaxUpdated.fromJson(data);
typedef OnQueryComplete$Query$FeedMaxUpdated = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$FeedMaxUpdated?,
);

class Options$Query$FeedMaxUpdated
    extends graphql.QueryOptions<Query$FeedMaxUpdated> {
  Options$Query$FeedMaxUpdated({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FeedMaxUpdated? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$FeedMaxUpdated? onComplete,
    graphql.OnQueryError? onError,
  }) : onCompleteWithParsed = onComplete,
       super(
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
                 data == null ? null : _parserFn$Query$FeedMaxUpdated(data),
               ),
         onError: onError,
         document: documentNodeQueryFeedMaxUpdated,
         parserFn: _parserFn$Query$FeedMaxUpdated,
       );

  final OnQueryComplete$Query$FeedMaxUpdated? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$FeedMaxUpdated
    extends graphql.WatchQueryOptions<Query$FeedMaxUpdated> {
  WatchOptions$Query$FeedMaxUpdated({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FeedMaxUpdated? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeQueryFeedMaxUpdated,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$FeedMaxUpdated,
       );
}

class FetchMoreOptions$Query$FeedMaxUpdated extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$FeedMaxUpdated({
    required graphql.UpdateQuery updateQuery,
  }) : super(
         updateQuery: updateQuery,
         document: documentNodeQueryFeedMaxUpdated,
       );
}

extension ClientExtension$Query$FeedMaxUpdated on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$FeedMaxUpdated>> query$FeedMaxUpdated([
    Options$Query$FeedMaxUpdated? options,
  ]) async => await this.query(options ?? Options$Query$FeedMaxUpdated());

  graphql.ObservableQuery<Query$FeedMaxUpdated> watchQuery$FeedMaxUpdated([
    WatchOptions$Query$FeedMaxUpdated? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$FeedMaxUpdated());

  void writeQuery$FeedMaxUpdated({
    required Query$FeedMaxUpdated data,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryFeedMaxUpdated),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$FeedMaxUpdated? readQuery$FeedMaxUpdated({bool optimistic = true}) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryFeedMaxUpdated),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$FeedMaxUpdated.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$FeedMaxUpdated> useQuery$FeedMaxUpdated([
  Options$Query$FeedMaxUpdated? options,
]) => graphql_flutter.useQuery(options ?? Options$Query$FeedMaxUpdated());
graphql.ObservableQuery<Query$FeedMaxUpdated> useWatchQuery$FeedMaxUpdated([
  WatchOptions$Query$FeedMaxUpdated? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$FeedMaxUpdated(),
);

class Query$FeedMaxUpdated$Widget
    extends graphql_flutter.Query<Query$FeedMaxUpdated> {
  Query$FeedMaxUpdated$Widget({
    widgets.Key? key,
    Options$Query$FeedMaxUpdated? options,
    required graphql_flutter.QueryBuilder<Query$FeedMaxUpdated> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$FeedMaxUpdated(),
         builder: builder,
       );
}

class Query$FeedMaxUpdated$findScenes {
  Query$FeedMaxUpdated$findScenes({
    required this.scenes,
    this.$__typename = 'FindScenesResultType',
  });

  factory Query$FeedMaxUpdated$findScenes.fromJson(Map<String, dynamic> json) {
    final l$scenes = json['scenes'];
    final l$$__typename = json['__typename'];
    return Query$FeedMaxUpdated$findScenes(
      scenes: (l$scenes as List<dynamic>)
          .map(
            (e) => Query$FeedMaxUpdated$findScenes$scenes.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Query$FeedMaxUpdated$findScenes$scenes> scenes;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$scenes = scenes;
    _resultData['scenes'] = l$scenes.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$scenes = scenes;
    final l$$__typename = $__typename;
    return Object.hashAll([
      Object.hashAll(l$scenes.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FeedMaxUpdated$findScenes ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$scenes = scenes;
    final lOther$scenes = other.scenes;
    if (l$scenes.length != lOther$scenes.length) {
      return false;
    }
    for (int i = 0; i < l$scenes.length; i++) {
      final l$scenes$entry = l$scenes[i];
      final lOther$scenes$entry = lOther$scenes[i];
      if (l$scenes$entry != lOther$scenes$entry) {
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

extension UtilityExtension$Query$FeedMaxUpdated$findScenes
    on Query$FeedMaxUpdated$findScenes {
  CopyWith$Query$FeedMaxUpdated$findScenes<Query$FeedMaxUpdated$findScenes>
  get copyWith => CopyWith$Query$FeedMaxUpdated$findScenes(this, (i) => i);
}

abstract class CopyWith$Query$FeedMaxUpdated$findScenes<TRes> {
  factory CopyWith$Query$FeedMaxUpdated$findScenes(
    Query$FeedMaxUpdated$findScenes instance,
    TRes Function(Query$FeedMaxUpdated$findScenes) then,
  ) = _CopyWithImpl$Query$FeedMaxUpdated$findScenes;

  factory CopyWith$Query$FeedMaxUpdated$findScenes.stub(TRes res) =
      _CopyWithStubImpl$Query$FeedMaxUpdated$findScenes;

  TRes call({
    List<Query$FeedMaxUpdated$findScenes$scenes>? scenes,
    String? $__typename,
  });
  TRes scenes(
    Iterable<Query$FeedMaxUpdated$findScenes$scenes> Function(
      Iterable<
        CopyWith$Query$FeedMaxUpdated$findScenes$scenes<
          Query$FeedMaxUpdated$findScenes$scenes
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$FeedMaxUpdated$findScenes<TRes>
    implements CopyWith$Query$FeedMaxUpdated$findScenes<TRes> {
  _CopyWithImpl$Query$FeedMaxUpdated$findScenes(this._instance, this._then);

  final Query$FeedMaxUpdated$findScenes _instance;

  final TRes Function(Query$FeedMaxUpdated$findScenes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? scenes = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$FeedMaxUpdated$findScenes(
          scenes: scenes == _undefined || scenes == null
              ? _instance.scenes
              : (scenes as List<Query$FeedMaxUpdated$findScenes$scenes>),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );

  TRes scenes(
    Iterable<Query$FeedMaxUpdated$findScenes$scenes> Function(
      Iterable<
        CopyWith$Query$FeedMaxUpdated$findScenes$scenes<
          Query$FeedMaxUpdated$findScenes$scenes
        >
      >,
    )
    _fn,
  ) => call(
    scenes: _fn(
      _instance.scenes.map(
        (e) => CopyWith$Query$FeedMaxUpdated$findScenes$scenes(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$FeedMaxUpdated$findScenes<TRes>
    implements CopyWith$Query$FeedMaxUpdated$findScenes<TRes> {
  _CopyWithStubImpl$Query$FeedMaxUpdated$findScenes(this._res);

  TRes _res;

  call({
    List<Query$FeedMaxUpdated$findScenes$scenes>? scenes,
    String? $__typename,
  }) => _res;

  scenes(_fn) => _res;
}

class Query$FeedMaxUpdated$findScenes$scenes {
  Query$FeedMaxUpdated$findScenes$scenes({
    required this.updated_at,
    this.$__typename = 'Scene',
  });

  factory Query$FeedMaxUpdated$findScenes$scenes.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$updated_at = json['updated_at'];
    final l$$__typename = json['__typename'];
    return Query$FeedMaxUpdated$findScenes$scenes(
      updated_at: timeFromJson(l$updated_at),
      $__typename: (l$$__typename as String),
    );
  }

  final DateTime updated_at;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$updated_at = updated_at;
    _resultData['updated_at'] = timeToJson(l$updated_at);
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$updated_at = updated_at;
    final l$$__typename = $__typename;
    return Object.hashAll([l$updated_at, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FeedMaxUpdated$findScenes$scenes ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$updated_at = updated_at;
    final lOther$updated_at = other.updated_at;
    if (l$updated_at != lOther$updated_at) {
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

extension UtilityExtension$Query$FeedMaxUpdated$findScenes$scenes
    on Query$FeedMaxUpdated$findScenes$scenes {
  CopyWith$Query$FeedMaxUpdated$findScenes$scenes<
    Query$FeedMaxUpdated$findScenes$scenes
  >
  get copyWith =>
      CopyWith$Query$FeedMaxUpdated$findScenes$scenes(this, (i) => i);
}

abstract class CopyWith$Query$FeedMaxUpdated$findScenes$scenes<TRes> {
  factory CopyWith$Query$FeedMaxUpdated$findScenes$scenes(
    Query$FeedMaxUpdated$findScenes$scenes instance,
    TRes Function(Query$FeedMaxUpdated$findScenes$scenes) then,
  ) = _CopyWithImpl$Query$FeedMaxUpdated$findScenes$scenes;

  factory CopyWith$Query$FeedMaxUpdated$findScenes$scenes.stub(TRes res) =
      _CopyWithStubImpl$Query$FeedMaxUpdated$findScenes$scenes;

  TRes call({DateTime? updated_at, String? $__typename});
}

class _CopyWithImpl$Query$FeedMaxUpdated$findScenes$scenes<TRes>
    implements CopyWith$Query$FeedMaxUpdated$findScenes$scenes<TRes> {
  _CopyWithImpl$Query$FeedMaxUpdated$findScenes$scenes(
    this._instance,
    this._then,
  );

  final Query$FeedMaxUpdated$findScenes$scenes _instance;

  final TRes Function(Query$FeedMaxUpdated$findScenes$scenes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? updated_at = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FeedMaxUpdated$findScenes$scenes(
      updated_at: updated_at == _undefined || updated_at == null
          ? _instance.updated_at
          : (updated_at as DateTime),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$FeedMaxUpdated$findScenes$scenes<TRes>
    implements CopyWith$Query$FeedMaxUpdated$findScenes$scenes<TRes> {
  _CopyWithStubImpl$Query$FeedMaxUpdated$findScenes$scenes(this._res);

  TRes _res;

  call({DateTime? updated_at, String? $__typename}) => _res;
}

class Query$FeedMaxUpdated$findGalleries {
  Query$FeedMaxUpdated$findGalleries({
    required this.galleries,
    this.$__typename = 'FindGalleriesResultType',
  });

  factory Query$FeedMaxUpdated$findGalleries.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$galleries = json['galleries'];
    final l$$__typename = json['__typename'];
    return Query$FeedMaxUpdated$findGalleries(
      galleries: (l$galleries as List<dynamic>)
          .map(
            (e) => Query$FeedMaxUpdated$findGalleries$galleries.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Query$FeedMaxUpdated$findGalleries$galleries> galleries;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$galleries = galleries;
    _resultData['galleries'] = l$galleries.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$galleries = galleries;
    final l$$__typename = $__typename;
    return Object.hashAll([
      Object.hashAll(l$galleries.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FeedMaxUpdated$findGalleries ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$galleries = galleries;
    final lOther$galleries = other.galleries;
    if (l$galleries.length != lOther$galleries.length) {
      return false;
    }
    for (int i = 0; i < l$galleries.length; i++) {
      final l$galleries$entry = l$galleries[i];
      final lOther$galleries$entry = lOther$galleries[i];
      if (l$galleries$entry != lOther$galleries$entry) {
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

extension UtilityExtension$Query$FeedMaxUpdated$findGalleries
    on Query$FeedMaxUpdated$findGalleries {
  CopyWith$Query$FeedMaxUpdated$findGalleries<
    Query$FeedMaxUpdated$findGalleries
  >
  get copyWith => CopyWith$Query$FeedMaxUpdated$findGalleries(this, (i) => i);
}

abstract class CopyWith$Query$FeedMaxUpdated$findGalleries<TRes> {
  factory CopyWith$Query$FeedMaxUpdated$findGalleries(
    Query$FeedMaxUpdated$findGalleries instance,
    TRes Function(Query$FeedMaxUpdated$findGalleries) then,
  ) = _CopyWithImpl$Query$FeedMaxUpdated$findGalleries;

  factory CopyWith$Query$FeedMaxUpdated$findGalleries.stub(TRes res) =
      _CopyWithStubImpl$Query$FeedMaxUpdated$findGalleries;

  TRes call({
    List<Query$FeedMaxUpdated$findGalleries$galleries>? galleries,
    String? $__typename,
  });
  TRes galleries(
    Iterable<Query$FeedMaxUpdated$findGalleries$galleries> Function(
      Iterable<
        CopyWith$Query$FeedMaxUpdated$findGalleries$galleries<
          Query$FeedMaxUpdated$findGalleries$galleries
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$FeedMaxUpdated$findGalleries<TRes>
    implements CopyWith$Query$FeedMaxUpdated$findGalleries<TRes> {
  _CopyWithImpl$Query$FeedMaxUpdated$findGalleries(this._instance, this._then);

  final Query$FeedMaxUpdated$findGalleries _instance;

  final TRes Function(Query$FeedMaxUpdated$findGalleries) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? galleries = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FeedMaxUpdated$findGalleries(
      galleries: galleries == _undefined || galleries == null
          ? _instance.galleries
          : (galleries as List<Query$FeedMaxUpdated$findGalleries$galleries>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes galleries(
    Iterable<Query$FeedMaxUpdated$findGalleries$galleries> Function(
      Iterable<
        CopyWith$Query$FeedMaxUpdated$findGalleries$galleries<
          Query$FeedMaxUpdated$findGalleries$galleries
        >
      >,
    )
    _fn,
  ) => call(
    galleries: _fn(
      _instance.galleries.map(
        (e) =>
            CopyWith$Query$FeedMaxUpdated$findGalleries$galleries(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$FeedMaxUpdated$findGalleries<TRes>
    implements CopyWith$Query$FeedMaxUpdated$findGalleries<TRes> {
  _CopyWithStubImpl$Query$FeedMaxUpdated$findGalleries(this._res);

  TRes _res;

  call({
    List<Query$FeedMaxUpdated$findGalleries$galleries>? galleries,
    String? $__typename,
  }) => _res;

  galleries(_fn) => _res;
}

class Query$FeedMaxUpdated$findGalleries$galleries {
  Query$FeedMaxUpdated$findGalleries$galleries({
    required this.updated_at,
    this.$__typename = 'Gallery',
  });

  factory Query$FeedMaxUpdated$findGalleries$galleries.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$updated_at = json['updated_at'];
    final l$$__typename = json['__typename'];
    return Query$FeedMaxUpdated$findGalleries$galleries(
      updated_at: timeFromJson(l$updated_at),
      $__typename: (l$$__typename as String),
    );
  }

  final DateTime updated_at;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$updated_at = updated_at;
    _resultData['updated_at'] = timeToJson(l$updated_at);
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$updated_at = updated_at;
    final l$$__typename = $__typename;
    return Object.hashAll([l$updated_at, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FeedMaxUpdated$findGalleries$galleries ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$updated_at = updated_at;
    final lOther$updated_at = other.updated_at;
    if (l$updated_at != lOther$updated_at) {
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

extension UtilityExtension$Query$FeedMaxUpdated$findGalleries$galleries
    on Query$FeedMaxUpdated$findGalleries$galleries {
  CopyWith$Query$FeedMaxUpdated$findGalleries$galleries<
    Query$FeedMaxUpdated$findGalleries$galleries
  >
  get copyWith =>
      CopyWith$Query$FeedMaxUpdated$findGalleries$galleries(this, (i) => i);
}

abstract class CopyWith$Query$FeedMaxUpdated$findGalleries$galleries<TRes> {
  factory CopyWith$Query$FeedMaxUpdated$findGalleries$galleries(
    Query$FeedMaxUpdated$findGalleries$galleries instance,
    TRes Function(Query$FeedMaxUpdated$findGalleries$galleries) then,
  ) = _CopyWithImpl$Query$FeedMaxUpdated$findGalleries$galleries;

  factory CopyWith$Query$FeedMaxUpdated$findGalleries$galleries.stub(TRes res) =
      _CopyWithStubImpl$Query$FeedMaxUpdated$findGalleries$galleries;

  TRes call({DateTime? updated_at, String? $__typename});
}

class _CopyWithImpl$Query$FeedMaxUpdated$findGalleries$galleries<TRes>
    implements CopyWith$Query$FeedMaxUpdated$findGalleries$galleries<TRes> {
  _CopyWithImpl$Query$FeedMaxUpdated$findGalleries$galleries(
    this._instance,
    this._then,
  );

  final Query$FeedMaxUpdated$findGalleries$galleries _instance;

  final TRes Function(Query$FeedMaxUpdated$findGalleries$galleries) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? updated_at = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FeedMaxUpdated$findGalleries$galleries(
      updated_at: updated_at == _undefined || updated_at == null
          ? _instance.updated_at
          : (updated_at as DateTime),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$FeedMaxUpdated$findGalleries$galleries<TRes>
    implements CopyWith$Query$FeedMaxUpdated$findGalleries$galleries<TRes> {
  _CopyWithStubImpl$Query$FeedMaxUpdated$findGalleries$galleries(this._res);

  TRes _res;

  call({DateTime? updated_at, String? $__typename}) => _res;
}

class Variables$Query$FeedSceneIds {
  factory Variables$Query$FeedSceneIds({
    Input$FindFilterType? filter,
    Input$SceneFilterType? scene_filter,
    List<String>? ids,
  }) => Variables$Query$FeedSceneIds._({
    if (filter != null) r'filter': filter,
    if (scene_filter != null) r'scene_filter': scene_filter,
    if (ids != null) r'ids': ids,
  });

  Variables$Query$FeedSceneIds._(this._$data);

  factory Variables$Query$FeedSceneIds.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('filter')) {
      final l$filter = data['filter'];
      result$data['filter'] = l$filter == null
          ? null
          : Input$FindFilterType.fromJson((l$filter as Map<String, dynamic>));
    }
    if (data.containsKey('scene_filter')) {
      final l$scene_filter = data['scene_filter'];
      result$data['scene_filter'] = l$scene_filter == null
          ? null
          : Input$SceneFilterType.fromJson(
              (l$scene_filter as Map<String, dynamic>),
            );
    }
    if (data.containsKey('ids')) {
      final l$ids = data['ids'];
      result$data['ids'] = (l$ids as List<dynamic>?)
          ?.map((e) => (e as String))
          .toList();
    }
    return Variables$Query$FeedSceneIds._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$FindFilterType? get filter =>
      (_$data['filter'] as Input$FindFilterType?);

  Input$SceneFilterType? get scene_filter =>
      (_$data['scene_filter'] as Input$SceneFilterType?);

  List<String>? get ids => (_$data['ids'] as List<String>?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('filter')) {
      final l$filter = filter;
      result$data['filter'] = l$filter?.toJson();
    }
    if (_$data.containsKey('scene_filter')) {
      final l$scene_filter = scene_filter;
      result$data['scene_filter'] = l$scene_filter?.toJson();
    }
    if (_$data.containsKey('ids')) {
      final l$ids = ids;
      result$data['ids'] = l$ids?.map((e) => e).toList();
    }
    return result$data;
  }

  CopyWith$Variables$Query$FeedSceneIds<Variables$Query$FeedSceneIds>
  get copyWith => CopyWith$Variables$Query$FeedSceneIds(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$FeedSceneIds ||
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
    final l$scene_filter = scene_filter;
    final lOther$scene_filter = other.scene_filter;
    if (_$data.containsKey('scene_filter') !=
        other._$data.containsKey('scene_filter')) {
      return false;
    }
    if (l$scene_filter != lOther$scene_filter) {
      return false;
    }
    final l$ids = ids;
    final lOther$ids = other.ids;
    if (_$data.containsKey('ids') != other._$data.containsKey('ids')) {
      return false;
    }
    if (l$ids != null && lOther$ids != null) {
      if (l$ids.length != lOther$ids.length) {
        return false;
      }
      for (int i = 0; i < l$ids.length; i++) {
        final l$ids$entry = l$ids[i];
        final lOther$ids$entry = lOther$ids[i];
        if (l$ids$entry != lOther$ids$entry) {
          return false;
        }
      }
    } else if (l$ids != lOther$ids) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$filter = filter;
    final l$scene_filter = scene_filter;
    final l$ids = ids;
    return Object.hashAll([
      _$data.containsKey('filter') ? l$filter : const {},
      _$data.containsKey('scene_filter') ? l$scene_filter : const {},
      _$data.containsKey('ids')
          ? l$ids == null
                ? null
                : Object.hashAll(l$ids.map((v) => v))
          : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$FeedSceneIds<TRes> {
  factory CopyWith$Variables$Query$FeedSceneIds(
    Variables$Query$FeedSceneIds instance,
    TRes Function(Variables$Query$FeedSceneIds) then,
  ) = _CopyWithImpl$Variables$Query$FeedSceneIds;

  factory CopyWith$Variables$Query$FeedSceneIds.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$FeedSceneIds;

  TRes call({
    Input$FindFilterType? filter,
    Input$SceneFilterType? scene_filter,
    List<String>? ids,
  });
}

class _CopyWithImpl$Variables$Query$FeedSceneIds<TRes>
    implements CopyWith$Variables$Query$FeedSceneIds<TRes> {
  _CopyWithImpl$Variables$Query$FeedSceneIds(this._instance, this._then);

  final Variables$Query$FeedSceneIds _instance;

  final TRes Function(Variables$Query$FeedSceneIds) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? filter = _undefined,
    Object? scene_filter = _undefined,
    Object? ids = _undefined,
  }) => _then(
    Variables$Query$FeedSceneIds._({
      ..._instance._$data,
      if (filter != _undefined) 'filter': (filter as Input$FindFilterType?),
      if (scene_filter != _undefined)
        'scene_filter': (scene_filter as Input$SceneFilterType?),
      if (ids != _undefined) 'ids': (ids as List<String>?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$FeedSceneIds<TRes>
    implements CopyWith$Variables$Query$FeedSceneIds<TRes> {
  _CopyWithStubImpl$Variables$Query$FeedSceneIds(this._res);

  TRes _res;

  call({
    Input$FindFilterType? filter,
    Input$SceneFilterType? scene_filter,
    List<String>? ids,
  }) => _res;
}

class Query$FeedSceneIds {
  Query$FeedSceneIds({required this.findScenes, this.$__typename = 'Query'});

  factory Query$FeedSceneIds.fromJson(Map<String, dynamic> json) {
    final l$findScenes = json['findScenes'];
    final l$$__typename = json['__typename'];
    return Query$FeedSceneIds(
      findScenes: Query$FeedSceneIds$findScenes.fromJson(
        (l$findScenes as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$FeedSceneIds$findScenes findScenes;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findScenes = findScenes;
    _resultData['findScenes'] = l$findScenes.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findScenes = findScenes;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findScenes, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FeedSceneIds || runtimeType != other.runtimeType) {
      return false;
    }
    final l$findScenes = findScenes;
    final lOther$findScenes = other.findScenes;
    if (l$findScenes != lOther$findScenes) {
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

extension UtilityExtension$Query$FeedSceneIds on Query$FeedSceneIds {
  CopyWith$Query$FeedSceneIds<Query$FeedSceneIds> get copyWith =>
      CopyWith$Query$FeedSceneIds(this, (i) => i);
}

abstract class CopyWith$Query$FeedSceneIds<TRes> {
  factory CopyWith$Query$FeedSceneIds(
    Query$FeedSceneIds instance,
    TRes Function(Query$FeedSceneIds) then,
  ) = _CopyWithImpl$Query$FeedSceneIds;

  factory CopyWith$Query$FeedSceneIds.stub(TRes res) =
      _CopyWithStubImpl$Query$FeedSceneIds;

  TRes call({Query$FeedSceneIds$findScenes? findScenes, String? $__typename});
  CopyWith$Query$FeedSceneIds$findScenes<TRes> get findScenes;
}

class _CopyWithImpl$Query$FeedSceneIds<TRes>
    implements CopyWith$Query$FeedSceneIds<TRes> {
  _CopyWithImpl$Query$FeedSceneIds(this._instance, this._then);

  final Query$FeedSceneIds _instance;

  final TRes Function(Query$FeedSceneIds) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findScenes = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FeedSceneIds(
      findScenes: findScenes == _undefined || findScenes == null
          ? _instance.findScenes
          : (findScenes as Query$FeedSceneIds$findScenes),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$FeedSceneIds$findScenes<TRes> get findScenes {
    final local$findScenes = _instance.findScenes;
    return CopyWith$Query$FeedSceneIds$findScenes(
      local$findScenes,
      (e) => call(findScenes: e),
    );
  }
}

class _CopyWithStubImpl$Query$FeedSceneIds<TRes>
    implements CopyWith$Query$FeedSceneIds<TRes> {
  _CopyWithStubImpl$Query$FeedSceneIds(this._res);

  TRes _res;

  call({Query$FeedSceneIds$findScenes? findScenes, String? $__typename}) =>
      _res;

  CopyWith$Query$FeedSceneIds$findScenes<TRes> get findScenes =>
      CopyWith$Query$FeedSceneIds$findScenes.stub(_res);
}

const documentNodeQueryFeedSceneIds = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'FeedSceneIds'),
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
          variable: VariableNode(name: NameNode(value: 'scene_filter')),
          type: NamedTypeNode(
            name: NameNode(value: 'SceneFilterType'),
            isNonNull: false,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'ids')),
          type: ListTypeNode(
            type: NamedTypeNode(name: NameNode(value: 'ID'), isNonNull: true),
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
            name: NameNode(value: 'findScenes'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: VariableNode(name: NameNode(value: 'filter')),
              ),
              ArgumentNode(
                name: NameNode(value: 'scene_filter'),
                value: VariableNode(name: NameNode(value: 'scene_filter')),
              ),
              ArgumentNode(
                name: NameNode(value: 'ids'),
                value: VariableNode(name: NameNode(value: 'ids')),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'scenes'),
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
Query$FeedSceneIds _parserFn$Query$FeedSceneIds(Map<String, dynamic> data) =>
    Query$FeedSceneIds.fromJson(data);
typedef OnQueryComplete$Query$FeedSceneIds = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$FeedSceneIds?,
);

class Options$Query$FeedSceneIds
    extends graphql.QueryOptions<Query$FeedSceneIds> {
  Options$Query$FeedSceneIds({
    String? operationName,
    Variables$Query$FeedSceneIds? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FeedSceneIds? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$FeedSceneIds? onComplete,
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
                 data == null ? null : _parserFn$Query$FeedSceneIds(data),
               ),
         onError: onError,
         document: documentNodeQueryFeedSceneIds,
         parserFn: _parserFn$Query$FeedSceneIds,
       );

  final OnQueryComplete$Query$FeedSceneIds? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$FeedSceneIds
    extends graphql.WatchQueryOptions<Query$FeedSceneIds> {
  WatchOptions$Query$FeedSceneIds({
    String? operationName,
    Variables$Query$FeedSceneIds? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FeedSceneIds? typedOptimisticResult,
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
         document: documentNodeQueryFeedSceneIds,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$FeedSceneIds,
       );
}

class FetchMoreOptions$Query$FeedSceneIds extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$FeedSceneIds({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$FeedSceneIds? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryFeedSceneIds,
       );
}

extension ClientExtension$Query$FeedSceneIds on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$FeedSceneIds>> query$FeedSceneIds([
    Options$Query$FeedSceneIds? options,
  ]) async => await this.query(options ?? Options$Query$FeedSceneIds());

  graphql.ObservableQuery<Query$FeedSceneIds> watchQuery$FeedSceneIds([
    WatchOptions$Query$FeedSceneIds? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$FeedSceneIds());

  void writeQuery$FeedSceneIds({
    required Query$FeedSceneIds data,
    Variables$Query$FeedSceneIds? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryFeedSceneIds),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$FeedSceneIds? readQuery$FeedSceneIds({
    Variables$Query$FeedSceneIds? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryFeedSceneIds),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$FeedSceneIds.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$FeedSceneIds> useQuery$FeedSceneIds([
  Options$Query$FeedSceneIds? options,
]) => graphql_flutter.useQuery(options ?? Options$Query$FeedSceneIds());
graphql.ObservableQuery<Query$FeedSceneIds> useWatchQuery$FeedSceneIds([
  WatchOptions$Query$FeedSceneIds? options,
]) =>
    graphql_flutter.useWatchQuery(options ?? WatchOptions$Query$FeedSceneIds());

class Query$FeedSceneIds$Widget
    extends graphql_flutter.Query<Query$FeedSceneIds> {
  Query$FeedSceneIds$Widget({
    widgets.Key? key,
    Options$Query$FeedSceneIds? options,
    required graphql_flutter.QueryBuilder<Query$FeedSceneIds> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$FeedSceneIds(),
         builder: builder,
       );
}

class Query$FeedSceneIds$findScenes {
  Query$FeedSceneIds$findScenes({
    required this.scenes,
    this.$__typename = 'FindScenesResultType',
  });

  factory Query$FeedSceneIds$findScenes.fromJson(Map<String, dynamic> json) {
    final l$scenes = json['scenes'];
    final l$$__typename = json['__typename'];
    return Query$FeedSceneIds$findScenes(
      scenes: (l$scenes as List<dynamic>)
          .map(
            (e) => Query$FeedSceneIds$findScenes$scenes.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Query$FeedSceneIds$findScenes$scenes> scenes;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$scenes = scenes;
    _resultData['scenes'] = l$scenes.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$scenes = scenes;
    final l$$__typename = $__typename;
    return Object.hashAll([
      Object.hashAll(l$scenes.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FeedSceneIds$findScenes ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$scenes = scenes;
    final lOther$scenes = other.scenes;
    if (l$scenes.length != lOther$scenes.length) {
      return false;
    }
    for (int i = 0; i < l$scenes.length; i++) {
      final l$scenes$entry = l$scenes[i];
      final lOther$scenes$entry = lOther$scenes[i];
      if (l$scenes$entry != lOther$scenes$entry) {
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

extension UtilityExtension$Query$FeedSceneIds$findScenes
    on Query$FeedSceneIds$findScenes {
  CopyWith$Query$FeedSceneIds$findScenes<Query$FeedSceneIds$findScenes>
  get copyWith => CopyWith$Query$FeedSceneIds$findScenes(this, (i) => i);
}

abstract class CopyWith$Query$FeedSceneIds$findScenes<TRes> {
  factory CopyWith$Query$FeedSceneIds$findScenes(
    Query$FeedSceneIds$findScenes instance,
    TRes Function(Query$FeedSceneIds$findScenes) then,
  ) = _CopyWithImpl$Query$FeedSceneIds$findScenes;

  factory CopyWith$Query$FeedSceneIds$findScenes.stub(TRes res) =
      _CopyWithStubImpl$Query$FeedSceneIds$findScenes;

  TRes call({
    List<Query$FeedSceneIds$findScenes$scenes>? scenes,
    String? $__typename,
  });
  TRes scenes(
    Iterable<Query$FeedSceneIds$findScenes$scenes> Function(
      Iterable<
        CopyWith$Query$FeedSceneIds$findScenes$scenes<
          Query$FeedSceneIds$findScenes$scenes
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$FeedSceneIds$findScenes<TRes>
    implements CopyWith$Query$FeedSceneIds$findScenes<TRes> {
  _CopyWithImpl$Query$FeedSceneIds$findScenes(this._instance, this._then);

  final Query$FeedSceneIds$findScenes _instance;

  final TRes Function(Query$FeedSceneIds$findScenes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? scenes = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$FeedSceneIds$findScenes(
          scenes: scenes == _undefined || scenes == null
              ? _instance.scenes
              : (scenes as List<Query$FeedSceneIds$findScenes$scenes>),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );

  TRes scenes(
    Iterable<Query$FeedSceneIds$findScenes$scenes> Function(
      Iterable<
        CopyWith$Query$FeedSceneIds$findScenes$scenes<
          Query$FeedSceneIds$findScenes$scenes
        >
      >,
    )
    _fn,
  ) => call(
    scenes: _fn(
      _instance.scenes.map(
        (e) => CopyWith$Query$FeedSceneIds$findScenes$scenes(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$FeedSceneIds$findScenes<TRes>
    implements CopyWith$Query$FeedSceneIds$findScenes<TRes> {
  _CopyWithStubImpl$Query$FeedSceneIds$findScenes(this._res);

  TRes _res;

  call({
    List<Query$FeedSceneIds$findScenes$scenes>? scenes,
    String? $__typename,
  }) => _res;

  scenes(_fn) => _res;
}

class Query$FeedSceneIds$findScenes$scenes {
  Query$FeedSceneIds$findScenes$scenes({
    required this.id,
    this.$__typename = 'Scene',
  });

  factory Query$FeedSceneIds$findScenes$scenes.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Query$FeedSceneIds$findScenes$scenes(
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
    if (other is! Query$FeedSceneIds$findScenes$scenes ||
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

extension UtilityExtension$Query$FeedSceneIds$findScenes$scenes
    on Query$FeedSceneIds$findScenes$scenes {
  CopyWith$Query$FeedSceneIds$findScenes$scenes<
    Query$FeedSceneIds$findScenes$scenes
  >
  get copyWith => CopyWith$Query$FeedSceneIds$findScenes$scenes(this, (i) => i);
}

abstract class CopyWith$Query$FeedSceneIds$findScenes$scenes<TRes> {
  factory CopyWith$Query$FeedSceneIds$findScenes$scenes(
    Query$FeedSceneIds$findScenes$scenes instance,
    TRes Function(Query$FeedSceneIds$findScenes$scenes) then,
  ) = _CopyWithImpl$Query$FeedSceneIds$findScenes$scenes;

  factory CopyWith$Query$FeedSceneIds$findScenes$scenes.stub(TRes res) =
      _CopyWithStubImpl$Query$FeedSceneIds$findScenes$scenes;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Query$FeedSceneIds$findScenes$scenes<TRes>
    implements CopyWith$Query$FeedSceneIds$findScenes$scenes<TRes> {
  _CopyWithImpl$Query$FeedSceneIds$findScenes$scenes(
    this._instance,
    this._then,
  );

  final Query$FeedSceneIds$findScenes$scenes _instance;

  final TRes Function(Query$FeedSceneIds$findScenes$scenes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$FeedSceneIds$findScenes$scenes(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Query$FeedSceneIds$findScenes$scenes<TRes>
    implements CopyWith$Query$FeedSceneIds$findScenes$scenes<TRes> {
  _CopyWithStubImpl$Query$FeedSceneIds$findScenes$scenes(this._res);

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}

class Variables$Query$FeedGalleryIds {
  factory Variables$Query$FeedGalleryIds({
    Input$FindFilterType? filter,
    Input$GalleryFilterType? gallery_filter,
    List<String>? ids,
  }) => Variables$Query$FeedGalleryIds._({
    if (filter != null) r'filter': filter,
    if (gallery_filter != null) r'gallery_filter': gallery_filter,
    if (ids != null) r'ids': ids,
  });

  Variables$Query$FeedGalleryIds._(this._$data);

  factory Variables$Query$FeedGalleryIds.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('filter')) {
      final l$filter = data['filter'];
      result$data['filter'] = l$filter == null
          ? null
          : Input$FindFilterType.fromJson((l$filter as Map<String, dynamic>));
    }
    if (data.containsKey('gallery_filter')) {
      final l$gallery_filter = data['gallery_filter'];
      result$data['gallery_filter'] = l$gallery_filter == null
          ? null
          : Input$GalleryFilterType.fromJson(
              (l$gallery_filter as Map<String, dynamic>),
            );
    }
    if (data.containsKey('ids')) {
      final l$ids = data['ids'];
      result$data['ids'] = (l$ids as List<dynamic>?)
          ?.map((e) => (e as String))
          .toList();
    }
    return Variables$Query$FeedGalleryIds._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$FindFilterType? get filter =>
      (_$data['filter'] as Input$FindFilterType?);

  Input$GalleryFilterType? get gallery_filter =>
      (_$data['gallery_filter'] as Input$GalleryFilterType?);

  List<String>? get ids => (_$data['ids'] as List<String>?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('filter')) {
      final l$filter = filter;
      result$data['filter'] = l$filter?.toJson();
    }
    if (_$data.containsKey('gallery_filter')) {
      final l$gallery_filter = gallery_filter;
      result$data['gallery_filter'] = l$gallery_filter?.toJson();
    }
    if (_$data.containsKey('ids')) {
      final l$ids = ids;
      result$data['ids'] = l$ids?.map((e) => e).toList();
    }
    return result$data;
  }

  CopyWith$Variables$Query$FeedGalleryIds<Variables$Query$FeedGalleryIds>
  get copyWith => CopyWith$Variables$Query$FeedGalleryIds(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$FeedGalleryIds ||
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
    final l$gallery_filter = gallery_filter;
    final lOther$gallery_filter = other.gallery_filter;
    if (_$data.containsKey('gallery_filter') !=
        other._$data.containsKey('gallery_filter')) {
      return false;
    }
    if (l$gallery_filter != lOther$gallery_filter) {
      return false;
    }
    final l$ids = ids;
    final lOther$ids = other.ids;
    if (_$data.containsKey('ids') != other._$data.containsKey('ids')) {
      return false;
    }
    if (l$ids != null && lOther$ids != null) {
      if (l$ids.length != lOther$ids.length) {
        return false;
      }
      for (int i = 0; i < l$ids.length; i++) {
        final l$ids$entry = l$ids[i];
        final lOther$ids$entry = lOther$ids[i];
        if (l$ids$entry != lOther$ids$entry) {
          return false;
        }
      }
    } else if (l$ids != lOther$ids) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$filter = filter;
    final l$gallery_filter = gallery_filter;
    final l$ids = ids;
    return Object.hashAll([
      _$data.containsKey('filter') ? l$filter : const {},
      _$data.containsKey('gallery_filter') ? l$gallery_filter : const {},
      _$data.containsKey('ids')
          ? l$ids == null
                ? null
                : Object.hashAll(l$ids.map((v) => v))
          : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$FeedGalleryIds<TRes> {
  factory CopyWith$Variables$Query$FeedGalleryIds(
    Variables$Query$FeedGalleryIds instance,
    TRes Function(Variables$Query$FeedGalleryIds) then,
  ) = _CopyWithImpl$Variables$Query$FeedGalleryIds;

  factory CopyWith$Variables$Query$FeedGalleryIds.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$FeedGalleryIds;

  TRes call({
    Input$FindFilterType? filter,
    Input$GalleryFilterType? gallery_filter,
    List<String>? ids,
  });
}

class _CopyWithImpl$Variables$Query$FeedGalleryIds<TRes>
    implements CopyWith$Variables$Query$FeedGalleryIds<TRes> {
  _CopyWithImpl$Variables$Query$FeedGalleryIds(this._instance, this._then);

  final Variables$Query$FeedGalleryIds _instance;

  final TRes Function(Variables$Query$FeedGalleryIds) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? filter = _undefined,
    Object? gallery_filter = _undefined,
    Object? ids = _undefined,
  }) => _then(
    Variables$Query$FeedGalleryIds._({
      ..._instance._$data,
      if (filter != _undefined) 'filter': (filter as Input$FindFilterType?),
      if (gallery_filter != _undefined)
        'gallery_filter': (gallery_filter as Input$GalleryFilterType?),
      if (ids != _undefined) 'ids': (ids as List<String>?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$FeedGalleryIds<TRes>
    implements CopyWith$Variables$Query$FeedGalleryIds<TRes> {
  _CopyWithStubImpl$Variables$Query$FeedGalleryIds(this._res);

  TRes _res;

  call({
    Input$FindFilterType? filter,
    Input$GalleryFilterType? gallery_filter,
    List<String>? ids,
  }) => _res;
}

class Query$FeedGalleryIds {
  Query$FeedGalleryIds({
    required this.findGalleries,
    this.$__typename = 'Query',
  });

  factory Query$FeedGalleryIds.fromJson(Map<String, dynamic> json) {
    final l$findGalleries = json['findGalleries'];
    final l$$__typename = json['__typename'];
    return Query$FeedGalleryIds(
      findGalleries: Query$FeedGalleryIds$findGalleries.fromJson(
        (l$findGalleries as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$FeedGalleryIds$findGalleries findGalleries;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findGalleries = findGalleries;
    _resultData['findGalleries'] = l$findGalleries.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findGalleries = findGalleries;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findGalleries, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FeedGalleryIds || runtimeType != other.runtimeType) {
      return false;
    }
    final l$findGalleries = findGalleries;
    final lOther$findGalleries = other.findGalleries;
    if (l$findGalleries != lOther$findGalleries) {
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

extension UtilityExtension$Query$FeedGalleryIds on Query$FeedGalleryIds {
  CopyWith$Query$FeedGalleryIds<Query$FeedGalleryIds> get copyWith =>
      CopyWith$Query$FeedGalleryIds(this, (i) => i);
}

abstract class CopyWith$Query$FeedGalleryIds<TRes> {
  factory CopyWith$Query$FeedGalleryIds(
    Query$FeedGalleryIds instance,
    TRes Function(Query$FeedGalleryIds) then,
  ) = _CopyWithImpl$Query$FeedGalleryIds;

  factory CopyWith$Query$FeedGalleryIds.stub(TRes res) =
      _CopyWithStubImpl$Query$FeedGalleryIds;

  TRes call({
    Query$FeedGalleryIds$findGalleries? findGalleries,
    String? $__typename,
  });
  CopyWith$Query$FeedGalleryIds$findGalleries<TRes> get findGalleries;
}

class _CopyWithImpl$Query$FeedGalleryIds<TRes>
    implements CopyWith$Query$FeedGalleryIds<TRes> {
  _CopyWithImpl$Query$FeedGalleryIds(this._instance, this._then);

  final Query$FeedGalleryIds _instance;

  final TRes Function(Query$FeedGalleryIds) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findGalleries = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FeedGalleryIds(
      findGalleries: findGalleries == _undefined || findGalleries == null
          ? _instance.findGalleries
          : (findGalleries as Query$FeedGalleryIds$findGalleries),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$FeedGalleryIds$findGalleries<TRes> get findGalleries {
    final local$findGalleries = _instance.findGalleries;
    return CopyWith$Query$FeedGalleryIds$findGalleries(
      local$findGalleries,
      (e) => call(findGalleries: e),
    );
  }
}

class _CopyWithStubImpl$Query$FeedGalleryIds<TRes>
    implements CopyWith$Query$FeedGalleryIds<TRes> {
  _CopyWithStubImpl$Query$FeedGalleryIds(this._res);

  TRes _res;

  call({
    Query$FeedGalleryIds$findGalleries? findGalleries,
    String? $__typename,
  }) => _res;

  CopyWith$Query$FeedGalleryIds$findGalleries<TRes> get findGalleries =>
      CopyWith$Query$FeedGalleryIds$findGalleries.stub(_res);
}

const documentNodeQueryFeedGalleryIds = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'FeedGalleryIds'),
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
          variable: VariableNode(name: NameNode(value: 'gallery_filter')),
          type: NamedTypeNode(
            name: NameNode(value: 'GalleryFilterType'),
            isNonNull: false,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'ids')),
          type: ListTypeNode(
            type: NamedTypeNode(name: NameNode(value: 'ID'), isNonNull: true),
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
            name: NameNode(value: 'findGalleries'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: VariableNode(name: NameNode(value: 'filter')),
              ),
              ArgumentNode(
                name: NameNode(value: 'gallery_filter'),
                value: VariableNode(name: NameNode(value: 'gallery_filter')),
              ),
              ArgumentNode(
                name: NameNode(value: 'ids'),
                value: VariableNode(name: NameNode(value: 'ids')),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'galleries'),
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
Query$FeedGalleryIds _parserFn$Query$FeedGalleryIds(
  Map<String, dynamic> data,
) => Query$FeedGalleryIds.fromJson(data);
typedef OnQueryComplete$Query$FeedGalleryIds = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$FeedGalleryIds?,
);

class Options$Query$FeedGalleryIds
    extends graphql.QueryOptions<Query$FeedGalleryIds> {
  Options$Query$FeedGalleryIds({
    String? operationName,
    Variables$Query$FeedGalleryIds? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FeedGalleryIds? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$FeedGalleryIds? onComplete,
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
                 data == null ? null : _parserFn$Query$FeedGalleryIds(data),
               ),
         onError: onError,
         document: documentNodeQueryFeedGalleryIds,
         parserFn: _parserFn$Query$FeedGalleryIds,
       );

  final OnQueryComplete$Query$FeedGalleryIds? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$FeedGalleryIds
    extends graphql.WatchQueryOptions<Query$FeedGalleryIds> {
  WatchOptions$Query$FeedGalleryIds({
    String? operationName,
    Variables$Query$FeedGalleryIds? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FeedGalleryIds? typedOptimisticResult,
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
         document: documentNodeQueryFeedGalleryIds,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$FeedGalleryIds,
       );
}

class FetchMoreOptions$Query$FeedGalleryIds extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$FeedGalleryIds({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$FeedGalleryIds? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryFeedGalleryIds,
       );
}

extension ClientExtension$Query$FeedGalleryIds on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$FeedGalleryIds>> query$FeedGalleryIds([
    Options$Query$FeedGalleryIds? options,
  ]) async => await this.query(options ?? Options$Query$FeedGalleryIds());

  graphql.ObservableQuery<Query$FeedGalleryIds> watchQuery$FeedGalleryIds([
    WatchOptions$Query$FeedGalleryIds? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$FeedGalleryIds());

  void writeQuery$FeedGalleryIds({
    required Query$FeedGalleryIds data,
    Variables$Query$FeedGalleryIds? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryFeedGalleryIds),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$FeedGalleryIds? readQuery$FeedGalleryIds({
    Variables$Query$FeedGalleryIds? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryFeedGalleryIds),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$FeedGalleryIds.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$FeedGalleryIds> useQuery$FeedGalleryIds([
  Options$Query$FeedGalleryIds? options,
]) => graphql_flutter.useQuery(options ?? Options$Query$FeedGalleryIds());
graphql.ObservableQuery<Query$FeedGalleryIds> useWatchQuery$FeedGalleryIds([
  WatchOptions$Query$FeedGalleryIds? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$FeedGalleryIds(),
);

class Query$FeedGalleryIds$Widget
    extends graphql_flutter.Query<Query$FeedGalleryIds> {
  Query$FeedGalleryIds$Widget({
    widgets.Key? key,
    Options$Query$FeedGalleryIds? options,
    required graphql_flutter.QueryBuilder<Query$FeedGalleryIds> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$FeedGalleryIds(),
         builder: builder,
       );
}

class Query$FeedGalleryIds$findGalleries {
  Query$FeedGalleryIds$findGalleries({
    required this.galleries,
    this.$__typename = 'FindGalleriesResultType',
  });

  factory Query$FeedGalleryIds$findGalleries.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$galleries = json['galleries'];
    final l$$__typename = json['__typename'];
    return Query$FeedGalleryIds$findGalleries(
      galleries: (l$galleries as List<dynamic>)
          .map(
            (e) => Query$FeedGalleryIds$findGalleries$galleries.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Query$FeedGalleryIds$findGalleries$galleries> galleries;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$galleries = galleries;
    _resultData['galleries'] = l$galleries.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$galleries = galleries;
    final l$$__typename = $__typename;
    return Object.hashAll([
      Object.hashAll(l$galleries.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FeedGalleryIds$findGalleries ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$galleries = galleries;
    final lOther$galleries = other.galleries;
    if (l$galleries.length != lOther$galleries.length) {
      return false;
    }
    for (int i = 0; i < l$galleries.length; i++) {
      final l$galleries$entry = l$galleries[i];
      final lOther$galleries$entry = lOther$galleries[i];
      if (l$galleries$entry != lOther$galleries$entry) {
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

extension UtilityExtension$Query$FeedGalleryIds$findGalleries
    on Query$FeedGalleryIds$findGalleries {
  CopyWith$Query$FeedGalleryIds$findGalleries<
    Query$FeedGalleryIds$findGalleries
  >
  get copyWith => CopyWith$Query$FeedGalleryIds$findGalleries(this, (i) => i);
}

abstract class CopyWith$Query$FeedGalleryIds$findGalleries<TRes> {
  factory CopyWith$Query$FeedGalleryIds$findGalleries(
    Query$FeedGalleryIds$findGalleries instance,
    TRes Function(Query$FeedGalleryIds$findGalleries) then,
  ) = _CopyWithImpl$Query$FeedGalleryIds$findGalleries;

  factory CopyWith$Query$FeedGalleryIds$findGalleries.stub(TRes res) =
      _CopyWithStubImpl$Query$FeedGalleryIds$findGalleries;

  TRes call({
    List<Query$FeedGalleryIds$findGalleries$galleries>? galleries,
    String? $__typename,
  });
  TRes galleries(
    Iterable<Query$FeedGalleryIds$findGalleries$galleries> Function(
      Iterable<
        CopyWith$Query$FeedGalleryIds$findGalleries$galleries<
          Query$FeedGalleryIds$findGalleries$galleries
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$FeedGalleryIds$findGalleries<TRes>
    implements CopyWith$Query$FeedGalleryIds$findGalleries<TRes> {
  _CopyWithImpl$Query$FeedGalleryIds$findGalleries(this._instance, this._then);

  final Query$FeedGalleryIds$findGalleries _instance;

  final TRes Function(Query$FeedGalleryIds$findGalleries) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? galleries = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FeedGalleryIds$findGalleries(
      galleries: galleries == _undefined || galleries == null
          ? _instance.galleries
          : (galleries as List<Query$FeedGalleryIds$findGalleries$galleries>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes galleries(
    Iterable<Query$FeedGalleryIds$findGalleries$galleries> Function(
      Iterable<
        CopyWith$Query$FeedGalleryIds$findGalleries$galleries<
          Query$FeedGalleryIds$findGalleries$galleries
        >
      >,
    )
    _fn,
  ) => call(
    galleries: _fn(
      _instance.galleries.map(
        (e) =>
            CopyWith$Query$FeedGalleryIds$findGalleries$galleries(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$FeedGalleryIds$findGalleries<TRes>
    implements CopyWith$Query$FeedGalleryIds$findGalleries<TRes> {
  _CopyWithStubImpl$Query$FeedGalleryIds$findGalleries(this._res);

  TRes _res;

  call({
    List<Query$FeedGalleryIds$findGalleries$galleries>? galleries,
    String? $__typename,
  }) => _res;

  galleries(_fn) => _res;
}

class Query$FeedGalleryIds$findGalleries$galleries {
  Query$FeedGalleryIds$findGalleries$galleries({
    required this.id,
    this.$__typename = 'Gallery',
  });

  factory Query$FeedGalleryIds$findGalleries$galleries.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Query$FeedGalleryIds$findGalleries$galleries(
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
    if (other is! Query$FeedGalleryIds$findGalleries$galleries ||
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

extension UtilityExtension$Query$FeedGalleryIds$findGalleries$galleries
    on Query$FeedGalleryIds$findGalleries$galleries {
  CopyWith$Query$FeedGalleryIds$findGalleries$galleries<
    Query$FeedGalleryIds$findGalleries$galleries
  >
  get copyWith =>
      CopyWith$Query$FeedGalleryIds$findGalleries$galleries(this, (i) => i);
}

abstract class CopyWith$Query$FeedGalleryIds$findGalleries$galleries<TRes> {
  factory CopyWith$Query$FeedGalleryIds$findGalleries$galleries(
    Query$FeedGalleryIds$findGalleries$galleries instance,
    TRes Function(Query$FeedGalleryIds$findGalleries$galleries) then,
  ) = _CopyWithImpl$Query$FeedGalleryIds$findGalleries$galleries;

  factory CopyWith$Query$FeedGalleryIds$findGalleries$galleries.stub(TRes res) =
      _CopyWithStubImpl$Query$FeedGalleryIds$findGalleries$galleries;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Query$FeedGalleryIds$findGalleries$galleries<TRes>
    implements CopyWith$Query$FeedGalleryIds$findGalleries$galleries<TRes> {
  _CopyWithImpl$Query$FeedGalleryIds$findGalleries$galleries(
    this._instance,
    this._then,
  );

  final Query$FeedGalleryIds$findGalleries$galleries _instance;

  final TRes Function(Query$FeedGalleryIds$findGalleries$galleries) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$FeedGalleryIds$findGalleries$galleries(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Query$FeedGalleryIds$findGalleries$galleries<TRes>
    implements CopyWith$Query$FeedGalleryIds$findGalleries$galleries<TRes> {
  _CopyWithStubImpl$Query$FeedGalleryIds$findGalleries$galleries(this._res);

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}

class Variables$Query$FeedGalleryCardsByIds {
  factory Variables$Query$FeedGalleryCardsByIds({
    List<String>? ids,
    required int per_page,
  }) => Variables$Query$FeedGalleryCardsByIds._({
    if (ids != null) r'ids': ids,
    r'per_page': per_page,
  });

  Variables$Query$FeedGalleryCardsByIds._(this._$data);

  factory Variables$Query$FeedGalleryCardsByIds.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('ids')) {
      final l$ids = data['ids'];
      result$data['ids'] = (l$ids as List<dynamic>?)
          ?.map((e) => (e as String))
          .toList();
    }
    final l$per_page = data['per_page'];
    result$data['per_page'] = (l$per_page as int);
    return Variables$Query$FeedGalleryCardsByIds._(result$data);
  }

  Map<String, dynamic> _$data;

  List<String>? get ids => (_$data['ids'] as List<String>?);

  int get per_page => (_$data['per_page'] as int);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('ids')) {
      final l$ids = ids;
      result$data['ids'] = l$ids?.map((e) => e).toList();
    }
    final l$per_page = per_page;
    result$data['per_page'] = l$per_page;
    return result$data;
  }

  CopyWith$Variables$Query$FeedGalleryCardsByIds<
    Variables$Query$FeedGalleryCardsByIds
  >
  get copyWith =>
      CopyWith$Variables$Query$FeedGalleryCardsByIds(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$FeedGalleryCardsByIds ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$ids = ids;
    final lOther$ids = other.ids;
    if (_$data.containsKey('ids') != other._$data.containsKey('ids')) {
      return false;
    }
    if (l$ids != null && lOther$ids != null) {
      if (l$ids.length != lOther$ids.length) {
        return false;
      }
      for (int i = 0; i < l$ids.length; i++) {
        final l$ids$entry = l$ids[i];
        final lOther$ids$entry = lOther$ids[i];
        if (l$ids$entry != lOther$ids$entry) {
          return false;
        }
      }
    } else if (l$ids != lOther$ids) {
      return false;
    }
    final l$per_page = per_page;
    final lOther$per_page = other.per_page;
    if (l$per_page != lOther$per_page) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$ids = ids;
    final l$per_page = per_page;
    return Object.hashAll([
      _$data.containsKey('ids')
          ? l$ids == null
                ? null
                : Object.hashAll(l$ids.map((v) => v))
          : const {},
      l$per_page,
    ]);
  }
}

abstract class CopyWith$Variables$Query$FeedGalleryCardsByIds<TRes> {
  factory CopyWith$Variables$Query$FeedGalleryCardsByIds(
    Variables$Query$FeedGalleryCardsByIds instance,
    TRes Function(Variables$Query$FeedGalleryCardsByIds) then,
  ) = _CopyWithImpl$Variables$Query$FeedGalleryCardsByIds;

  factory CopyWith$Variables$Query$FeedGalleryCardsByIds.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$FeedGalleryCardsByIds;

  TRes call({List<String>? ids, int? per_page});
}

class _CopyWithImpl$Variables$Query$FeedGalleryCardsByIds<TRes>
    implements CopyWith$Variables$Query$FeedGalleryCardsByIds<TRes> {
  _CopyWithImpl$Variables$Query$FeedGalleryCardsByIds(
    this._instance,
    this._then,
  );

  final Variables$Query$FeedGalleryCardsByIds _instance;

  final TRes Function(Variables$Query$FeedGalleryCardsByIds) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? ids = _undefined, Object? per_page = _undefined}) => _then(
    Variables$Query$FeedGalleryCardsByIds._({
      ..._instance._$data,
      if (ids != _undefined) 'ids': (ids as List<String>?),
      if (per_page != _undefined && per_page != null)
        'per_page': (per_page as int),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$FeedGalleryCardsByIds<TRes>
    implements CopyWith$Variables$Query$FeedGalleryCardsByIds<TRes> {
  _CopyWithStubImpl$Variables$Query$FeedGalleryCardsByIds(this._res);

  TRes _res;

  call({List<String>? ids, int? per_page}) => _res;
}

class Query$FeedGalleryCardsByIds {
  Query$FeedGalleryCardsByIds({
    required this.findGalleries,
    this.$__typename = 'Query',
  });

  factory Query$FeedGalleryCardsByIds.fromJson(Map<String, dynamic> json) {
    final l$findGalleries = json['findGalleries'];
    final l$$__typename = json['__typename'];
    return Query$FeedGalleryCardsByIds(
      findGalleries: Query$FeedGalleryCardsByIds$findGalleries.fromJson(
        (l$findGalleries as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$FeedGalleryCardsByIds$findGalleries findGalleries;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findGalleries = findGalleries;
    _resultData['findGalleries'] = l$findGalleries.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findGalleries = findGalleries;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findGalleries, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FeedGalleryCardsByIds ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$findGalleries = findGalleries;
    final lOther$findGalleries = other.findGalleries;
    if (l$findGalleries != lOther$findGalleries) {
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

extension UtilityExtension$Query$FeedGalleryCardsByIds
    on Query$FeedGalleryCardsByIds {
  CopyWith$Query$FeedGalleryCardsByIds<Query$FeedGalleryCardsByIds>
  get copyWith => CopyWith$Query$FeedGalleryCardsByIds(this, (i) => i);
}

abstract class CopyWith$Query$FeedGalleryCardsByIds<TRes> {
  factory CopyWith$Query$FeedGalleryCardsByIds(
    Query$FeedGalleryCardsByIds instance,
    TRes Function(Query$FeedGalleryCardsByIds) then,
  ) = _CopyWithImpl$Query$FeedGalleryCardsByIds;

  factory CopyWith$Query$FeedGalleryCardsByIds.stub(TRes res) =
      _CopyWithStubImpl$Query$FeedGalleryCardsByIds;

  TRes call({
    Query$FeedGalleryCardsByIds$findGalleries? findGalleries,
    String? $__typename,
  });
  CopyWith$Query$FeedGalleryCardsByIds$findGalleries<TRes> get findGalleries;
}

class _CopyWithImpl$Query$FeedGalleryCardsByIds<TRes>
    implements CopyWith$Query$FeedGalleryCardsByIds<TRes> {
  _CopyWithImpl$Query$FeedGalleryCardsByIds(this._instance, this._then);

  final Query$FeedGalleryCardsByIds _instance;

  final TRes Function(Query$FeedGalleryCardsByIds) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findGalleries = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FeedGalleryCardsByIds(
      findGalleries: findGalleries == _undefined || findGalleries == null
          ? _instance.findGalleries
          : (findGalleries as Query$FeedGalleryCardsByIds$findGalleries),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$FeedGalleryCardsByIds$findGalleries<TRes> get findGalleries {
    final local$findGalleries = _instance.findGalleries;
    return CopyWith$Query$FeedGalleryCardsByIds$findGalleries(
      local$findGalleries,
      (e) => call(findGalleries: e),
    );
  }
}

class _CopyWithStubImpl$Query$FeedGalleryCardsByIds<TRes>
    implements CopyWith$Query$FeedGalleryCardsByIds<TRes> {
  _CopyWithStubImpl$Query$FeedGalleryCardsByIds(this._res);

  TRes _res;

  call({
    Query$FeedGalleryCardsByIds$findGalleries? findGalleries,
    String? $__typename,
  }) => _res;

  CopyWith$Query$FeedGalleryCardsByIds$findGalleries<TRes> get findGalleries =>
      CopyWith$Query$FeedGalleryCardsByIds$findGalleries.stub(_res);
}

const documentNodeQueryFeedGalleryCardsByIds = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'FeedGalleryCardsByIds'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'ids')),
          type: ListTypeNode(
            type: NamedTypeNode(name: NameNode(value: 'ID'), isNonNull: true),
            isNonNull: false,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'per_page')),
          type: NamedTypeNode(name: NameNode(value: 'Int'), isNonNull: true),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'findGalleries'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'ids'),
                value: VariableNode(name: NameNode(value: 'ids')),
              ),
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: ObjectValueNode(
                  fields: [
                    ObjectFieldNode(
                      name: NameNode(value: 'per_page'),
                      value: VariableNode(name: NameNode(value: 'per_page')),
                    ),
                  ],
                ),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'galleries'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FragmentSpreadNode(
                        name: NameNode(value: 'GalleryCard'),
                        directives: [],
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
    fragmentDefinitionGalleryCard,
    fragmentDefinitionStudioRef,
  ],
);
Query$FeedGalleryCardsByIds _parserFn$Query$FeedGalleryCardsByIds(
  Map<String, dynamic> data,
) => Query$FeedGalleryCardsByIds.fromJson(data);
typedef OnQueryComplete$Query$FeedGalleryCardsByIds = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$FeedGalleryCardsByIds?,
);

class Options$Query$FeedGalleryCardsByIds
    extends graphql.QueryOptions<Query$FeedGalleryCardsByIds> {
  Options$Query$FeedGalleryCardsByIds({
    String? operationName,
    required Variables$Query$FeedGalleryCardsByIds variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FeedGalleryCardsByIds? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$FeedGalleryCardsByIds? onComplete,
    graphql.OnQueryError? onError,
  }) : onCompleteWithParsed = onComplete,
       super(
         variables: variables.toJson(),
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
                     : _parserFn$Query$FeedGalleryCardsByIds(data),
               ),
         onError: onError,
         document: documentNodeQueryFeedGalleryCardsByIds,
         parserFn: _parserFn$Query$FeedGalleryCardsByIds,
       );

  final OnQueryComplete$Query$FeedGalleryCardsByIds? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$FeedGalleryCardsByIds
    extends graphql.WatchQueryOptions<Query$FeedGalleryCardsByIds> {
  WatchOptions$Query$FeedGalleryCardsByIds({
    String? operationName,
    required Variables$Query$FeedGalleryCardsByIds variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FeedGalleryCardsByIds? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeQueryFeedGalleryCardsByIds,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$FeedGalleryCardsByIds,
       );
}

class FetchMoreOptions$Query$FeedGalleryCardsByIds
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$FeedGalleryCardsByIds({
    required graphql.UpdateQuery updateQuery,
    required Variables$Query$FeedGalleryCardsByIds variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables.toJson(),
         document: documentNodeQueryFeedGalleryCardsByIds,
       );
}

extension ClientExtension$Query$FeedGalleryCardsByIds on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$FeedGalleryCardsByIds>>
  query$FeedGalleryCardsByIds(
    Options$Query$FeedGalleryCardsByIds options,
  ) async => await this.query(options);

  graphql.ObservableQuery<Query$FeedGalleryCardsByIds>
  watchQuery$FeedGalleryCardsByIds(
    WatchOptions$Query$FeedGalleryCardsByIds options,
  ) => this.watchQuery(options);

  void writeQuery$FeedGalleryCardsByIds({
    required Query$FeedGalleryCardsByIds data,
    required Variables$Query$FeedGalleryCardsByIds variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(
        document: documentNodeQueryFeedGalleryCardsByIds,
      ),
      variables: variables.toJson(),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$FeedGalleryCardsByIds? readQuery$FeedGalleryCardsByIds({
    required Variables$Query$FeedGalleryCardsByIds variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryFeedGalleryCardsByIds,
        ),
        variables: variables.toJson(),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$FeedGalleryCardsByIds.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$FeedGalleryCardsByIds>
useQuery$FeedGalleryCardsByIds(Options$Query$FeedGalleryCardsByIds options) =>
    graphql_flutter.useQuery(options);
graphql.ObservableQuery<Query$FeedGalleryCardsByIds>
useWatchQuery$FeedGalleryCardsByIds(
  WatchOptions$Query$FeedGalleryCardsByIds options,
) => graphql_flutter.useWatchQuery(options);

class Query$FeedGalleryCardsByIds$Widget
    extends graphql_flutter.Query<Query$FeedGalleryCardsByIds> {
  Query$FeedGalleryCardsByIds$Widget({
    widgets.Key? key,
    required Options$Query$FeedGalleryCardsByIds options,
    required graphql_flutter.QueryBuilder<Query$FeedGalleryCardsByIds> builder,
  }) : super(key: key, options: options, builder: builder);
}

class Query$FeedGalleryCardsByIds$findGalleries {
  Query$FeedGalleryCardsByIds$findGalleries({
    required this.galleries,
    this.$__typename = 'FindGalleriesResultType',
  });

  factory Query$FeedGalleryCardsByIds$findGalleries.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$galleries = json['galleries'];
    final l$$__typename = json['__typename'];
    return Query$FeedGalleryCardsByIds$findGalleries(
      galleries: (l$galleries as List<dynamic>)
          .map(
            (e) => Fragment$GalleryCard.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Fragment$GalleryCard> galleries;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$galleries = galleries;
    _resultData['galleries'] = l$galleries.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$galleries = galleries;
    final l$$__typename = $__typename;
    return Object.hashAll([
      Object.hashAll(l$galleries.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FeedGalleryCardsByIds$findGalleries ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$galleries = galleries;
    final lOther$galleries = other.galleries;
    if (l$galleries.length != lOther$galleries.length) {
      return false;
    }
    for (int i = 0; i < l$galleries.length; i++) {
      final l$galleries$entry = l$galleries[i];
      final lOther$galleries$entry = lOther$galleries[i];
      if (l$galleries$entry != lOther$galleries$entry) {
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

extension UtilityExtension$Query$FeedGalleryCardsByIds$findGalleries
    on Query$FeedGalleryCardsByIds$findGalleries {
  CopyWith$Query$FeedGalleryCardsByIds$findGalleries<
    Query$FeedGalleryCardsByIds$findGalleries
  >
  get copyWith =>
      CopyWith$Query$FeedGalleryCardsByIds$findGalleries(this, (i) => i);
}

abstract class CopyWith$Query$FeedGalleryCardsByIds$findGalleries<TRes> {
  factory CopyWith$Query$FeedGalleryCardsByIds$findGalleries(
    Query$FeedGalleryCardsByIds$findGalleries instance,
    TRes Function(Query$FeedGalleryCardsByIds$findGalleries) then,
  ) = _CopyWithImpl$Query$FeedGalleryCardsByIds$findGalleries;

  factory CopyWith$Query$FeedGalleryCardsByIds$findGalleries.stub(TRes res) =
      _CopyWithStubImpl$Query$FeedGalleryCardsByIds$findGalleries;

  TRes call({List<Fragment$GalleryCard>? galleries, String? $__typename});
  TRes galleries(
    Iterable<Fragment$GalleryCard> Function(
      Iterable<CopyWith$Fragment$GalleryCard<Fragment$GalleryCard>>,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$FeedGalleryCardsByIds$findGalleries<TRes>
    implements CopyWith$Query$FeedGalleryCardsByIds$findGalleries<TRes> {
  _CopyWithImpl$Query$FeedGalleryCardsByIds$findGalleries(
    this._instance,
    this._then,
  );

  final Query$FeedGalleryCardsByIds$findGalleries _instance;

  final TRes Function(Query$FeedGalleryCardsByIds$findGalleries) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? galleries = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FeedGalleryCardsByIds$findGalleries(
      galleries: galleries == _undefined || galleries == null
          ? _instance.galleries
          : (galleries as List<Fragment$GalleryCard>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes galleries(
    Iterable<Fragment$GalleryCard> Function(
      Iterable<CopyWith$Fragment$GalleryCard<Fragment$GalleryCard>>,
    )
    _fn,
  ) => call(
    galleries: _fn(
      _instance.galleries.map(
        (e) => CopyWith$Fragment$GalleryCard(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$FeedGalleryCardsByIds$findGalleries<TRes>
    implements CopyWith$Query$FeedGalleryCardsByIds$findGalleries<TRes> {
  _CopyWithStubImpl$Query$FeedGalleryCardsByIds$findGalleries(this._res);

  TRes _res;

  call({List<Fragment$GalleryCard>? galleries, String? $__typename}) => _res;

  galleries(_fn) => _res;
}

class Variables$Query$FeedTagNames {
  factory Variables$Query$FeedTagNames({
    Input$FindFilterType? filter,
    Input$TagFilterType? tag_filter,
  }) => Variables$Query$FeedTagNames._({
    if (filter != null) r'filter': filter,
    if (tag_filter != null) r'tag_filter': tag_filter,
  });

  Variables$Query$FeedTagNames._(this._$data);

  factory Variables$Query$FeedTagNames.fromJson(Map<String, dynamic> data) {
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
    return Variables$Query$FeedTagNames._(result$data);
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

  CopyWith$Variables$Query$FeedTagNames<Variables$Query$FeedTagNames>
  get copyWith => CopyWith$Variables$Query$FeedTagNames(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$FeedTagNames ||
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

abstract class CopyWith$Variables$Query$FeedTagNames<TRes> {
  factory CopyWith$Variables$Query$FeedTagNames(
    Variables$Query$FeedTagNames instance,
    TRes Function(Variables$Query$FeedTagNames) then,
  ) = _CopyWithImpl$Variables$Query$FeedTagNames;

  factory CopyWith$Variables$Query$FeedTagNames.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$FeedTagNames;

  TRes call({Input$FindFilterType? filter, Input$TagFilterType? tag_filter});
}

class _CopyWithImpl$Variables$Query$FeedTagNames<TRes>
    implements CopyWith$Variables$Query$FeedTagNames<TRes> {
  _CopyWithImpl$Variables$Query$FeedTagNames(this._instance, this._then);

  final Variables$Query$FeedTagNames _instance;

  final TRes Function(Variables$Query$FeedTagNames) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? filter = _undefined, Object? tag_filter = _undefined}) =>
      _then(
        Variables$Query$FeedTagNames._({
          ..._instance._$data,
          if (filter != _undefined) 'filter': (filter as Input$FindFilterType?),
          if (tag_filter != _undefined)
            'tag_filter': (tag_filter as Input$TagFilterType?),
        }),
      );
}

class _CopyWithStubImpl$Variables$Query$FeedTagNames<TRes>
    implements CopyWith$Variables$Query$FeedTagNames<TRes> {
  _CopyWithStubImpl$Variables$Query$FeedTagNames(this._res);

  TRes _res;

  call({Input$FindFilterType? filter, Input$TagFilterType? tag_filter}) => _res;
}

class Query$FeedTagNames {
  Query$FeedTagNames({required this.findTags, this.$__typename = 'Query'});

  factory Query$FeedTagNames.fromJson(Map<String, dynamic> json) {
    final l$findTags = json['findTags'];
    final l$$__typename = json['__typename'];
    return Query$FeedTagNames(
      findTags: Query$FeedTagNames$findTags.fromJson(
        (l$findTags as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$FeedTagNames$findTags findTags;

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
    if (other is! Query$FeedTagNames || runtimeType != other.runtimeType) {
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

extension UtilityExtension$Query$FeedTagNames on Query$FeedTagNames {
  CopyWith$Query$FeedTagNames<Query$FeedTagNames> get copyWith =>
      CopyWith$Query$FeedTagNames(this, (i) => i);
}

abstract class CopyWith$Query$FeedTagNames<TRes> {
  factory CopyWith$Query$FeedTagNames(
    Query$FeedTagNames instance,
    TRes Function(Query$FeedTagNames) then,
  ) = _CopyWithImpl$Query$FeedTagNames;

  factory CopyWith$Query$FeedTagNames.stub(TRes res) =
      _CopyWithStubImpl$Query$FeedTagNames;

  TRes call({Query$FeedTagNames$findTags? findTags, String? $__typename});
  CopyWith$Query$FeedTagNames$findTags<TRes> get findTags;
}

class _CopyWithImpl$Query$FeedTagNames<TRes>
    implements CopyWith$Query$FeedTagNames<TRes> {
  _CopyWithImpl$Query$FeedTagNames(this._instance, this._then);

  final Query$FeedTagNames _instance;

  final TRes Function(Query$FeedTagNames) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findTags = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FeedTagNames(
      findTags: findTags == _undefined || findTags == null
          ? _instance.findTags
          : (findTags as Query$FeedTagNames$findTags),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$FeedTagNames$findTags<TRes> get findTags {
    final local$findTags = _instance.findTags;
    return CopyWith$Query$FeedTagNames$findTags(
      local$findTags,
      (e) => call(findTags: e),
    );
  }
}

class _CopyWithStubImpl$Query$FeedTagNames<TRes>
    implements CopyWith$Query$FeedTagNames<TRes> {
  _CopyWithStubImpl$Query$FeedTagNames(this._res);

  TRes _res;

  call({Query$FeedTagNames$findTags? findTags, String? $__typename}) => _res;

  CopyWith$Query$FeedTagNames$findTags<TRes> get findTags =>
      CopyWith$Query$FeedTagNames$findTags.stub(_res);
}

const documentNodeQueryFeedTagNames = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'FeedTagNames'),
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
                        name: NameNode(value: 'name'),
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
Query$FeedTagNames _parserFn$Query$FeedTagNames(Map<String, dynamic> data) =>
    Query$FeedTagNames.fromJson(data);
typedef OnQueryComplete$Query$FeedTagNames = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$FeedTagNames?,
);

class Options$Query$FeedTagNames
    extends graphql.QueryOptions<Query$FeedTagNames> {
  Options$Query$FeedTagNames({
    String? operationName,
    Variables$Query$FeedTagNames? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FeedTagNames? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$FeedTagNames? onComplete,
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
                 data == null ? null : _parserFn$Query$FeedTagNames(data),
               ),
         onError: onError,
         document: documentNodeQueryFeedTagNames,
         parserFn: _parserFn$Query$FeedTagNames,
       );

  final OnQueryComplete$Query$FeedTagNames? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$FeedTagNames
    extends graphql.WatchQueryOptions<Query$FeedTagNames> {
  WatchOptions$Query$FeedTagNames({
    String? operationName,
    Variables$Query$FeedTagNames? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FeedTagNames? typedOptimisticResult,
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
         document: documentNodeQueryFeedTagNames,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$FeedTagNames,
       );
}

class FetchMoreOptions$Query$FeedTagNames extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$FeedTagNames({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$FeedTagNames? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryFeedTagNames,
       );
}

extension ClientExtension$Query$FeedTagNames on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$FeedTagNames>> query$FeedTagNames([
    Options$Query$FeedTagNames? options,
  ]) async => await this.query(options ?? Options$Query$FeedTagNames());

  graphql.ObservableQuery<Query$FeedTagNames> watchQuery$FeedTagNames([
    WatchOptions$Query$FeedTagNames? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$FeedTagNames());

  void writeQuery$FeedTagNames({
    required Query$FeedTagNames data,
    Variables$Query$FeedTagNames? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryFeedTagNames),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$FeedTagNames? readQuery$FeedTagNames({
    Variables$Query$FeedTagNames? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryFeedTagNames),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$FeedTagNames.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$FeedTagNames> useQuery$FeedTagNames([
  Options$Query$FeedTagNames? options,
]) => graphql_flutter.useQuery(options ?? Options$Query$FeedTagNames());
graphql.ObservableQuery<Query$FeedTagNames> useWatchQuery$FeedTagNames([
  WatchOptions$Query$FeedTagNames? options,
]) =>
    graphql_flutter.useWatchQuery(options ?? WatchOptions$Query$FeedTagNames());

class Query$FeedTagNames$Widget
    extends graphql_flutter.Query<Query$FeedTagNames> {
  Query$FeedTagNames$Widget({
    widgets.Key? key,
    Options$Query$FeedTagNames? options,
    required graphql_flutter.QueryBuilder<Query$FeedTagNames> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$FeedTagNames(),
         builder: builder,
       );
}

class Query$FeedTagNames$findTags {
  Query$FeedTagNames$findTags({
    required this.tags,
    this.$__typename = 'FindTagsResultType',
  });

  factory Query$FeedTagNames$findTags.fromJson(Map<String, dynamic> json) {
    final l$tags = json['tags'];
    final l$$__typename = json['__typename'];
    return Query$FeedTagNames$findTags(
      tags: (l$tags as List<dynamic>)
          .map(
            (e) => Query$FeedTagNames$findTags$tags.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Query$FeedTagNames$findTags$tags> tags;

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
    if (other is! Query$FeedTagNames$findTags ||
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

extension UtilityExtension$Query$FeedTagNames$findTags
    on Query$FeedTagNames$findTags {
  CopyWith$Query$FeedTagNames$findTags<Query$FeedTagNames$findTags>
  get copyWith => CopyWith$Query$FeedTagNames$findTags(this, (i) => i);
}

abstract class CopyWith$Query$FeedTagNames$findTags<TRes> {
  factory CopyWith$Query$FeedTagNames$findTags(
    Query$FeedTagNames$findTags instance,
    TRes Function(Query$FeedTagNames$findTags) then,
  ) = _CopyWithImpl$Query$FeedTagNames$findTags;

  factory CopyWith$Query$FeedTagNames$findTags.stub(TRes res) =
      _CopyWithStubImpl$Query$FeedTagNames$findTags;

  TRes call({
    List<Query$FeedTagNames$findTags$tags>? tags,
    String? $__typename,
  });
  TRes tags(
    Iterable<Query$FeedTagNames$findTags$tags> Function(
      Iterable<
        CopyWith$Query$FeedTagNames$findTags$tags<
          Query$FeedTagNames$findTags$tags
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$FeedTagNames$findTags<TRes>
    implements CopyWith$Query$FeedTagNames$findTags<TRes> {
  _CopyWithImpl$Query$FeedTagNames$findTags(this._instance, this._then);

  final Query$FeedTagNames$findTags _instance;

  final TRes Function(Query$FeedTagNames$findTags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? tags = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$FeedTagNames$findTags(
          tags: tags == _undefined || tags == null
              ? _instance.tags
              : (tags as List<Query$FeedTagNames$findTags$tags>),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );

  TRes tags(
    Iterable<Query$FeedTagNames$findTags$tags> Function(
      Iterable<
        CopyWith$Query$FeedTagNames$findTags$tags<
          Query$FeedTagNames$findTags$tags
        >
      >,
    )
    _fn,
  ) => call(
    tags: _fn(
      _instance.tags.map(
        (e) => CopyWith$Query$FeedTagNames$findTags$tags(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$FeedTagNames$findTags<TRes>
    implements CopyWith$Query$FeedTagNames$findTags<TRes> {
  _CopyWithStubImpl$Query$FeedTagNames$findTags(this._res);

  TRes _res;

  call({List<Query$FeedTagNames$findTags$tags>? tags, String? $__typename}) =>
      _res;

  tags(_fn) => _res;
}

class Query$FeedTagNames$findTags$tags {
  Query$FeedTagNames$findTags$tags({
    required this.id,
    required this.name,
    this.$__typename = 'Tag',
  });

  factory Query$FeedTagNames$findTags$tags.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    return Query$FeedTagNames$findTags$tags(
      id: (l$id as String),
      name: (l$name as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String name;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$name = name;
    _resultData['name'] = l$name;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$name = name;
    final l$$__typename = $__typename;
    return Object.hashAll([l$id, l$name, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FeedTagNames$findTags$tags ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$name = name;
    final lOther$name = other.name;
    if (l$name != lOther$name) {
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

extension UtilityExtension$Query$FeedTagNames$findTags$tags
    on Query$FeedTagNames$findTags$tags {
  CopyWith$Query$FeedTagNames$findTags$tags<Query$FeedTagNames$findTags$tags>
  get copyWith => CopyWith$Query$FeedTagNames$findTags$tags(this, (i) => i);
}

abstract class CopyWith$Query$FeedTagNames$findTags$tags<TRes> {
  factory CopyWith$Query$FeedTagNames$findTags$tags(
    Query$FeedTagNames$findTags$tags instance,
    TRes Function(Query$FeedTagNames$findTags$tags) then,
  ) = _CopyWithImpl$Query$FeedTagNames$findTags$tags;

  factory CopyWith$Query$FeedTagNames$findTags$tags.stub(TRes res) =
      _CopyWithStubImpl$Query$FeedTagNames$findTags$tags;

  TRes call({String? id, String? name, String? $__typename});
}

class _CopyWithImpl$Query$FeedTagNames$findTags$tags<TRes>
    implements CopyWith$Query$FeedTagNames$findTags$tags<TRes> {
  _CopyWithImpl$Query$FeedTagNames$findTags$tags(this._instance, this._then);

  final Query$FeedTagNames$findTags$tags _instance;

  final TRes Function(Query$FeedTagNames$findTags$tags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FeedTagNames$findTags$tags(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      name: name == _undefined || name == null
          ? _instance.name
          : (name as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$FeedTagNames$findTags$tags<TRes>
    implements CopyWith$Query$FeedTagNames$findTags$tags<TRes> {
  _CopyWithStubImpl$Query$FeedTagNames$findTags$tags(this._res);

  TRes _res;

  call({String? id, String? name, String? $__typename}) => _res;
}

class Variables$Query$FeedPerformerNames {
  factory Variables$Query$FeedPerformerNames({
    Input$FindFilterType? filter,
    Input$PerformerFilterType? performer_filter,
  }) => Variables$Query$FeedPerformerNames._({
    if (filter != null) r'filter': filter,
    if (performer_filter != null) r'performer_filter': performer_filter,
  });

  Variables$Query$FeedPerformerNames._(this._$data);

  factory Variables$Query$FeedPerformerNames.fromJson(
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
    return Variables$Query$FeedPerformerNames._(result$data);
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

  CopyWith$Variables$Query$FeedPerformerNames<
    Variables$Query$FeedPerformerNames
  >
  get copyWith => CopyWith$Variables$Query$FeedPerformerNames(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$FeedPerformerNames ||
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

abstract class CopyWith$Variables$Query$FeedPerformerNames<TRes> {
  factory CopyWith$Variables$Query$FeedPerformerNames(
    Variables$Query$FeedPerformerNames instance,
    TRes Function(Variables$Query$FeedPerformerNames) then,
  ) = _CopyWithImpl$Variables$Query$FeedPerformerNames;

  factory CopyWith$Variables$Query$FeedPerformerNames.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$FeedPerformerNames;

  TRes call({
    Input$FindFilterType? filter,
    Input$PerformerFilterType? performer_filter,
  });
}

class _CopyWithImpl$Variables$Query$FeedPerformerNames<TRes>
    implements CopyWith$Variables$Query$FeedPerformerNames<TRes> {
  _CopyWithImpl$Variables$Query$FeedPerformerNames(this._instance, this._then);

  final Variables$Query$FeedPerformerNames _instance;

  final TRes Function(Variables$Query$FeedPerformerNames) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? filter = _undefined,
    Object? performer_filter = _undefined,
  }) => _then(
    Variables$Query$FeedPerformerNames._({
      ..._instance._$data,
      if (filter != _undefined) 'filter': (filter as Input$FindFilterType?),
      if (performer_filter != _undefined)
        'performer_filter': (performer_filter as Input$PerformerFilterType?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$FeedPerformerNames<TRes>
    implements CopyWith$Variables$Query$FeedPerformerNames<TRes> {
  _CopyWithStubImpl$Variables$Query$FeedPerformerNames(this._res);

  TRes _res;

  call({
    Input$FindFilterType? filter,
    Input$PerformerFilterType? performer_filter,
  }) => _res;
}

class Query$FeedPerformerNames {
  Query$FeedPerformerNames({
    required this.findPerformers,
    this.$__typename = 'Query',
  });

  factory Query$FeedPerformerNames.fromJson(Map<String, dynamic> json) {
    final l$findPerformers = json['findPerformers'];
    final l$$__typename = json['__typename'];
    return Query$FeedPerformerNames(
      findPerformers: Query$FeedPerformerNames$findPerformers.fromJson(
        (l$findPerformers as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$FeedPerformerNames$findPerformers findPerformers;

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
    if (other is! Query$FeedPerformerNames ||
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

extension UtilityExtension$Query$FeedPerformerNames
    on Query$FeedPerformerNames {
  CopyWith$Query$FeedPerformerNames<Query$FeedPerformerNames> get copyWith =>
      CopyWith$Query$FeedPerformerNames(this, (i) => i);
}

abstract class CopyWith$Query$FeedPerformerNames<TRes> {
  factory CopyWith$Query$FeedPerformerNames(
    Query$FeedPerformerNames instance,
    TRes Function(Query$FeedPerformerNames) then,
  ) = _CopyWithImpl$Query$FeedPerformerNames;

  factory CopyWith$Query$FeedPerformerNames.stub(TRes res) =
      _CopyWithStubImpl$Query$FeedPerformerNames;

  TRes call({
    Query$FeedPerformerNames$findPerformers? findPerformers,
    String? $__typename,
  });
  CopyWith$Query$FeedPerformerNames$findPerformers<TRes> get findPerformers;
}

class _CopyWithImpl$Query$FeedPerformerNames<TRes>
    implements CopyWith$Query$FeedPerformerNames<TRes> {
  _CopyWithImpl$Query$FeedPerformerNames(this._instance, this._then);

  final Query$FeedPerformerNames _instance;

  final TRes Function(Query$FeedPerformerNames) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findPerformers = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FeedPerformerNames(
      findPerformers: findPerformers == _undefined || findPerformers == null
          ? _instance.findPerformers
          : (findPerformers as Query$FeedPerformerNames$findPerformers),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$FeedPerformerNames$findPerformers<TRes> get findPerformers {
    final local$findPerformers = _instance.findPerformers;
    return CopyWith$Query$FeedPerformerNames$findPerformers(
      local$findPerformers,
      (e) => call(findPerformers: e),
    );
  }
}

class _CopyWithStubImpl$Query$FeedPerformerNames<TRes>
    implements CopyWith$Query$FeedPerformerNames<TRes> {
  _CopyWithStubImpl$Query$FeedPerformerNames(this._res);

  TRes _res;

  call({
    Query$FeedPerformerNames$findPerformers? findPerformers,
    String? $__typename,
  }) => _res;

  CopyWith$Query$FeedPerformerNames$findPerformers<TRes> get findPerformers =>
      CopyWith$Query$FeedPerformerNames$findPerformers.stub(_res);
}

const documentNodeQueryFeedPerformerNames = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'FeedPerformerNames'),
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
                        name: NameNode(value: 'name'),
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
Query$FeedPerformerNames _parserFn$Query$FeedPerformerNames(
  Map<String, dynamic> data,
) => Query$FeedPerformerNames.fromJson(data);
typedef OnQueryComplete$Query$FeedPerformerNames = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$FeedPerformerNames?,
);

class Options$Query$FeedPerformerNames
    extends graphql.QueryOptions<Query$FeedPerformerNames> {
  Options$Query$FeedPerformerNames({
    String? operationName,
    Variables$Query$FeedPerformerNames? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FeedPerformerNames? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$FeedPerformerNames? onComplete,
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
                 data == null ? null : _parserFn$Query$FeedPerformerNames(data),
               ),
         onError: onError,
         document: documentNodeQueryFeedPerformerNames,
         parserFn: _parserFn$Query$FeedPerformerNames,
       );

  final OnQueryComplete$Query$FeedPerformerNames? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$FeedPerformerNames
    extends graphql.WatchQueryOptions<Query$FeedPerformerNames> {
  WatchOptions$Query$FeedPerformerNames({
    String? operationName,
    Variables$Query$FeedPerformerNames? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FeedPerformerNames? typedOptimisticResult,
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
         document: documentNodeQueryFeedPerformerNames,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$FeedPerformerNames,
       );
}

class FetchMoreOptions$Query$FeedPerformerNames
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$FeedPerformerNames({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$FeedPerformerNames? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryFeedPerformerNames,
       );
}

extension ClientExtension$Query$FeedPerformerNames on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$FeedPerformerNames>>
  query$FeedPerformerNames([Options$Query$FeedPerformerNames? options]) async =>
      await this.query(options ?? Options$Query$FeedPerformerNames());

  graphql.ObservableQuery<Query$FeedPerformerNames>
  watchQuery$FeedPerformerNames([
    WatchOptions$Query$FeedPerformerNames? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$FeedPerformerNames());

  void writeQuery$FeedPerformerNames({
    required Query$FeedPerformerNames data,
    Variables$Query$FeedPerformerNames? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(
        document: documentNodeQueryFeedPerformerNames,
      ),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$FeedPerformerNames? readQuery$FeedPerformerNames({
    Variables$Query$FeedPerformerNames? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryFeedPerformerNames,
        ),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$FeedPerformerNames.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$FeedPerformerNames>
useQuery$FeedPerformerNames([Options$Query$FeedPerformerNames? options]) =>
    graphql_flutter.useQuery(options ?? Options$Query$FeedPerformerNames());
graphql.ObservableQuery<Query$FeedPerformerNames>
useWatchQuery$FeedPerformerNames([
  WatchOptions$Query$FeedPerformerNames? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$FeedPerformerNames(),
);

class Query$FeedPerformerNames$Widget
    extends graphql_flutter.Query<Query$FeedPerformerNames> {
  Query$FeedPerformerNames$Widget({
    widgets.Key? key,
    Options$Query$FeedPerformerNames? options,
    required graphql_flutter.QueryBuilder<Query$FeedPerformerNames> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$FeedPerformerNames(),
         builder: builder,
       );
}

class Query$FeedPerformerNames$findPerformers {
  Query$FeedPerformerNames$findPerformers({
    required this.performers,
    this.$__typename = 'FindPerformersResultType',
  });

  factory Query$FeedPerformerNames$findPerformers.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$performers = json['performers'];
    final l$$__typename = json['__typename'];
    return Query$FeedPerformerNames$findPerformers(
      performers: (l$performers as List<dynamic>)
          .map(
            (e) => Query$FeedPerformerNames$findPerformers$performers.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Query$FeedPerformerNames$findPerformers$performers> performers;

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
    if (other is! Query$FeedPerformerNames$findPerformers ||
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

extension UtilityExtension$Query$FeedPerformerNames$findPerformers
    on Query$FeedPerformerNames$findPerformers {
  CopyWith$Query$FeedPerformerNames$findPerformers<
    Query$FeedPerformerNames$findPerformers
  >
  get copyWith =>
      CopyWith$Query$FeedPerformerNames$findPerformers(this, (i) => i);
}

abstract class CopyWith$Query$FeedPerformerNames$findPerformers<TRes> {
  factory CopyWith$Query$FeedPerformerNames$findPerformers(
    Query$FeedPerformerNames$findPerformers instance,
    TRes Function(Query$FeedPerformerNames$findPerformers) then,
  ) = _CopyWithImpl$Query$FeedPerformerNames$findPerformers;

  factory CopyWith$Query$FeedPerformerNames$findPerformers.stub(TRes res) =
      _CopyWithStubImpl$Query$FeedPerformerNames$findPerformers;

  TRes call({
    List<Query$FeedPerformerNames$findPerformers$performers>? performers,
    String? $__typename,
  });
  TRes performers(
    Iterable<Query$FeedPerformerNames$findPerformers$performers> Function(
      Iterable<
        CopyWith$Query$FeedPerformerNames$findPerformers$performers<
          Query$FeedPerformerNames$findPerformers$performers
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$FeedPerformerNames$findPerformers<TRes>
    implements CopyWith$Query$FeedPerformerNames$findPerformers<TRes> {
  _CopyWithImpl$Query$FeedPerformerNames$findPerformers(
    this._instance,
    this._then,
  );

  final Query$FeedPerformerNames$findPerformers _instance;

  final TRes Function(Query$FeedPerformerNames$findPerformers) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? performers = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FeedPerformerNames$findPerformers(
      performers: performers == _undefined || performers == null
          ? _instance.performers
          : (performers
                as List<Query$FeedPerformerNames$findPerformers$performers>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes performers(
    Iterable<Query$FeedPerformerNames$findPerformers$performers> Function(
      Iterable<
        CopyWith$Query$FeedPerformerNames$findPerformers$performers<
          Query$FeedPerformerNames$findPerformers$performers
        >
      >,
    )
    _fn,
  ) => call(
    performers: _fn(
      _instance.performers.map(
        (e) => CopyWith$Query$FeedPerformerNames$findPerformers$performers(
          e,
          (i) => i,
        ),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$FeedPerformerNames$findPerformers<TRes>
    implements CopyWith$Query$FeedPerformerNames$findPerformers<TRes> {
  _CopyWithStubImpl$Query$FeedPerformerNames$findPerformers(this._res);

  TRes _res;

  call({
    List<Query$FeedPerformerNames$findPerformers$performers>? performers,
    String? $__typename,
  }) => _res;

  performers(_fn) => _res;
}

class Query$FeedPerformerNames$findPerformers$performers {
  Query$FeedPerformerNames$findPerformers$performers({
    required this.id,
    required this.name,
    this.$__typename = 'Performer',
  });

  factory Query$FeedPerformerNames$findPerformers$performers.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    return Query$FeedPerformerNames$findPerformers$performers(
      id: (l$id as String),
      name: (l$name as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String name;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$name = name;
    _resultData['name'] = l$name;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$name = name;
    final l$$__typename = $__typename;
    return Object.hashAll([l$id, l$name, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FeedPerformerNames$findPerformers$performers ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$name = name;
    final lOther$name = other.name;
    if (l$name != lOther$name) {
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

extension UtilityExtension$Query$FeedPerformerNames$findPerformers$performers
    on Query$FeedPerformerNames$findPerformers$performers {
  CopyWith$Query$FeedPerformerNames$findPerformers$performers<
    Query$FeedPerformerNames$findPerformers$performers
  >
  get copyWith => CopyWith$Query$FeedPerformerNames$findPerformers$performers(
    this,
    (i) => i,
  );
}

abstract class CopyWith$Query$FeedPerformerNames$findPerformers$performers<
  TRes
> {
  factory CopyWith$Query$FeedPerformerNames$findPerformers$performers(
    Query$FeedPerformerNames$findPerformers$performers instance,
    TRes Function(Query$FeedPerformerNames$findPerformers$performers) then,
  ) = _CopyWithImpl$Query$FeedPerformerNames$findPerformers$performers;

  factory CopyWith$Query$FeedPerformerNames$findPerformers$performers.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$FeedPerformerNames$findPerformers$performers;

  TRes call({String? id, String? name, String? $__typename});
}

class _CopyWithImpl$Query$FeedPerformerNames$findPerformers$performers<TRes>
    implements
        CopyWith$Query$FeedPerformerNames$findPerformers$performers<TRes> {
  _CopyWithImpl$Query$FeedPerformerNames$findPerformers$performers(
    this._instance,
    this._then,
  );

  final Query$FeedPerformerNames$findPerformers$performers _instance;

  final TRes Function(Query$FeedPerformerNames$findPerformers$performers) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FeedPerformerNames$findPerformers$performers(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      name: name == _undefined || name == null
          ? _instance.name
          : (name as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$FeedPerformerNames$findPerformers$performers<TRes>
    implements
        CopyWith$Query$FeedPerformerNames$findPerformers$performers<TRes> {
  _CopyWithStubImpl$Query$FeedPerformerNames$findPerformers$performers(
    this._res,
  );

  TRes _res;

  call({String? id, String? name, String? $__typename}) => _res;
}
