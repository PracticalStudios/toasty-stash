import '../../schema/types/filters.graphql.dart';

import 'dart:async';

import 'package:flutter/widgets.dart' as widgets;
import 'package:gql/ast.dart';
import 'package:graphql/client.dart' as graphql;
import 'package:graphql_flutter/graphql_flutter.dart' as graphql_flutter;

class Fragment$FolderRow {
  Fragment$FolderRow({
    required this.id,
    required this.path,
    this.parent_folder,
    this.$__typename = 'Folder',
  });

  factory Fragment$FolderRow.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$path = json['path'];
    final l$parent_folder = json['parent_folder'];
    final l$$__typename = json['__typename'];
    return Fragment$FolderRow(
      id: (l$id as String),
      path: (l$path as String),
      parent_folder: l$parent_folder == null
          ? null
          : Fragment$FolderRow$parent_folder.fromJson(
              (l$parent_folder as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String path;

  final Fragment$FolderRow$parent_folder? parent_folder;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$path = path;
    _resultData['path'] = l$path;
    final l$parent_folder = parent_folder;
    _resultData['parent_folder'] = l$parent_folder?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$path = path;
    final l$parent_folder = parent_folder;
    final l$$__typename = $__typename;
    return Object.hashAll([l$id, l$path, l$parent_folder, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$FolderRow || runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$path = path;
    final lOther$path = other.path;
    if (l$path != lOther$path) {
      return false;
    }
    final l$parent_folder = parent_folder;
    final lOther$parent_folder = other.parent_folder;
    if (l$parent_folder != lOther$parent_folder) {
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

extension UtilityExtension$Fragment$FolderRow on Fragment$FolderRow {
  CopyWith$Fragment$FolderRow<Fragment$FolderRow> get copyWith =>
      CopyWith$Fragment$FolderRow(this, (i) => i);
}

abstract class CopyWith$Fragment$FolderRow<TRes> {
  factory CopyWith$Fragment$FolderRow(
    Fragment$FolderRow instance,
    TRes Function(Fragment$FolderRow) then,
  ) = _CopyWithImpl$Fragment$FolderRow;

  factory CopyWith$Fragment$FolderRow.stub(TRes res) =
      _CopyWithStubImpl$Fragment$FolderRow;

  TRes call({
    String? id,
    String? path,
    Fragment$FolderRow$parent_folder? parent_folder,
    String? $__typename,
  });
  CopyWith$Fragment$FolderRow$parent_folder<TRes> get parent_folder;
}

class _CopyWithImpl$Fragment$FolderRow<TRes>
    implements CopyWith$Fragment$FolderRow<TRes> {
  _CopyWithImpl$Fragment$FolderRow(this._instance, this._then);

  final Fragment$FolderRow _instance;

  final TRes Function(Fragment$FolderRow) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? path = _undefined,
    Object? parent_folder = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$FolderRow(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      path: path == _undefined || path == null
          ? _instance.path
          : (path as String),
      parent_folder: parent_folder == _undefined
          ? _instance.parent_folder
          : (parent_folder as Fragment$FolderRow$parent_folder?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$FolderRow$parent_folder<TRes> get parent_folder {
    final local$parent_folder = _instance.parent_folder;
    return local$parent_folder == null
        ? CopyWith$Fragment$FolderRow$parent_folder.stub(_then(_instance))
        : CopyWith$Fragment$FolderRow$parent_folder(
            local$parent_folder,
            (e) => call(parent_folder: e),
          );
  }
}

class _CopyWithStubImpl$Fragment$FolderRow<TRes>
    implements CopyWith$Fragment$FolderRow<TRes> {
  _CopyWithStubImpl$Fragment$FolderRow(this._res);

  TRes _res;

  call({
    String? id,
    String? path,
    Fragment$FolderRow$parent_folder? parent_folder,
    String? $__typename,
  }) => _res;

  CopyWith$Fragment$FolderRow$parent_folder<TRes> get parent_folder =>
      CopyWith$Fragment$FolderRow$parent_folder.stub(_res);
}

const fragmentDefinitionFolderRow = FragmentDefinitionNode(
  name: NameNode(value: 'FolderRow'),
  typeCondition: TypeConditionNode(
    on: NamedTypeNode(name: NameNode(value: 'Folder'), isNonNull: false),
  ),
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
        name: NameNode(value: 'path'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'parent_folder'),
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
);
const documentNodeFragmentFolderRow = DocumentNode(
  definitions: [fragmentDefinitionFolderRow],
);

extension ClientExtension$Fragment$FolderRow on graphql.GraphQLClient {
  void writeFragment$FolderRow({
    required Fragment$FolderRow data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'FolderRow',
        document: documentNodeFragmentFolderRow,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$FolderRow? readFragment$FolderRow({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'FolderRow',
          document: documentNodeFragmentFolderRow,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$FolderRow.fromJson(result);
  }
}

class Fragment$FolderRow$parent_folder {
  Fragment$FolderRow$parent_folder({
    required this.id,
    this.$__typename = 'Folder',
  });

  factory Fragment$FolderRow$parent_folder.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Fragment$FolderRow$parent_folder(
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
    if (other is! Fragment$FolderRow$parent_folder ||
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

extension UtilityExtension$Fragment$FolderRow$parent_folder
    on Fragment$FolderRow$parent_folder {
  CopyWith$Fragment$FolderRow$parent_folder<Fragment$FolderRow$parent_folder>
  get copyWith => CopyWith$Fragment$FolderRow$parent_folder(this, (i) => i);
}

abstract class CopyWith$Fragment$FolderRow$parent_folder<TRes> {
  factory CopyWith$Fragment$FolderRow$parent_folder(
    Fragment$FolderRow$parent_folder instance,
    TRes Function(Fragment$FolderRow$parent_folder) then,
  ) = _CopyWithImpl$Fragment$FolderRow$parent_folder;

  factory CopyWith$Fragment$FolderRow$parent_folder.stub(TRes res) =
      _CopyWithStubImpl$Fragment$FolderRow$parent_folder;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Fragment$FolderRow$parent_folder<TRes>
    implements CopyWith$Fragment$FolderRow$parent_folder<TRes> {
  _CopyWithImpl$Fragment$FolderRow$parent_folder(this._instance, this._then);

  final Fragment$FolderRow$parent_folder _instance;

  final TRes Function(Fragment$FolderRow$parent_folder) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Fragment$FolderRow$parent_folder(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Fragment$FolderRow$parent_folder<TRes>
    implements CopyWith$Fragment$FolderRow$parent_folder<TRes> {
  _CopyWithStubImpl$Fragment$FolderRow$parent_folder(this._res);

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}

class Variables$Query$FindFolders {
  factory Variables$Query$FindFolders({
    Input$FolderFilterType? folder_filter,
    Input$FindFilterType? filter,
  }) => Variables$Query$FindFolders._({
    if (folder_filter != null) r'folder_filter': folder_filter,
    if (filter != null) r'filter': filter,
  });

  Variables$Query$FindFolders._(this._$data);

  factory Variables$Query$FindFolders.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('folder_filter')) {
      final l$folder_filter = data['folder_filter'];
      result$data['folder_filter'] = l$folder_filter == null
          ? null
          : Input$FolderFilterType.fromJson(
              (l$folder_filter as Map<String, dynamic>),
            );
    }
    if (data.containsKey('filter')) {
      final l$filter = data['filter'];
      result$data['filter'] = l$filter == null
          ? null
          : Input$FindFilterType.fromJson((l$filter as Map<String, dynamic>));
    }
    return Variables$Query$FindFolders._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$FolderFilterType? get folder_filter =>
      (_$data['folder_filter'] as Input$FolderFilterType?);

  Input$FindFilterType? get filter =>
      (_$data['filter'] as Input$FindFilterType?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('folder_filter')) {
      final l$folder_filter = folder_filter;
      result$data['folder_filter'] = l$folder_filter?.toJson();
    }
    if (_$data.containsKey('filter')) {
      final l$filter = filter;
      result$data['filter'] = l$filter?.toJson();
    }
    return result$data;
  }

  CopyWith$Variables$Query$FindFolders<Variables$Query$FindFolders>
  get copyWith => CopyWith$Variables$Query$FindFolders(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$FindFolders ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$folder_filter = folder_filter;
    final lOther$folder_filter = other.folder_filter;
    if (_$data.containsKey('folder_filter') !=
        other._$data.containsKey('folder_filter')) {
      return false;
    }
    if (l$folder_filter != lOther$folder_filter) {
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
    return true;
  }

  @override
  int get hashCode {
    final l$folder_filter = folder_filter;
    final l$filter = filter;
    return Object.hashAll([
      _$data.containsKey('folder_filter') ? l$folder_filter : const {},
      _$data.containsKey('filter') ? l$filter : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$FindFolders<TRes> {
  factory CopyWith$Variables$Query$FindFolders(
    Variables$Query$FindFolders instance,
    TRes Function(Variables$Query$FindFolders) then,
  ) = _CopyWithImpl$Variables$Query$FindFolders;

  factory CopyWith$Variables$Query$FindFolders.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$FindFolders;

  TRes call({
    Input$FolderFilterType? folder_filter,
    Input$FindFilterType? filter,
  });
}

class _CopyWithImpl$Variables$Query$FindFolders<TRes>
    implements CopyWith$Variables$Query$FindFolders<TRes> {
  _CopyWithImpl$Variables$Query$FindFolders(this._instance, this._then);

  final Variables$Query$FindFolders _instance;

  final TRes Function(Variables$Query$FindFolders) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? folder_filter = _undefined,
    Object? filter = _undefined,
  }) => _then(
    Variables$Query$FindFolders._({
      ..._instance._$data,
      if (folder_filter != _undefined)
        'folder_filter': (folder_filter as Input$FolderFilterType?),
      if (filter != _undefined) 'filter': (filter as Input$FindFilterType?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$FindFolders<TRes>
    implements CopyWith$Variables$Query$FindFolders<TRes> {
  _CopyWithStubImpl$Variables$Query$FindFolders(this._res);

  TRes _res;

  call({Input$FolderFilterType? folder_filter, Input$FindFilterType? filter}) =>
      _res;
}

class Query$FindFolders {
  Query$FindFolders({required this.findFolders, this.$__typename = 'Query'});

  factory Query$FindFolders.fromJson(Map<String, dynamic> json) {
    final l$findFolders = json['findFolders'];
    final l$$__typename = json['__typename'];
    return Query$FindFolders(
      findFolders: Query$FindFolders$findFolders.fromJson(
        (l$findFolders as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$FindFolders$findFolders findFolders;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findFolders = findFolders;
    _resultData['findFolders'] = l$findFolders.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findFolders = findFolders;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findFolders, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FindFolders || runtimeType != other.runtimeType) {
      return false;
    }
    final l$findFolders = findFolders;
    final lOther$findFolders = other.findFolders;
    if (l$findFolders != lOther$findFolders) {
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

extension UtilityExtension$Query$FindFolders on Query$FindFolders {
  CopyWith$Query$FindFolders<Query$FindFolders> get copyWith =>
      CopyWith$Query$FindFolders(this, (i) => i);
}

abstract class CopyWith$Query$FindFolders<TRes> {
  factory CopyWith$Query$FindFolders(
    Query$FindFolders instance,
    TRes Function(Query$FindFolders) then,
  ) = _CopyWithImpl$Query$FindFolders;

  factory CopyWith$Query$FindFolders.stub(TRes res) =
      _CopyWithStubImpl$Query$FindFolders;

  TRes call({Query$FindFolders$findFolders? findFolders, String? $__typename});
  CopyWith$Query$FindFolders$findFolders<TRes> get findFolders;
}

class _CopyWithImpl$Query$FindFolders<TRes>
    implements CopyWith$Query$FindFolders<TRes> {
  _CopyWithImpl$Query$FindFolders(this._instance, this._then);

  final Query$FindFolders _instance;

  final TRes Function(Query$FindFolders) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findFolders = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FindFolders(
      findFolders: findFolders == _undefined || findFolders == null
          ? _instance.findFolders
          : (findFolders as Query$FindFolders$findFolders),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$FindFolders$findFolders<TRes> get findFolders {
    final local$findFolders = _instance.findFolders;
    return CopyWith$Query$FindFolders$findFolders(
      local$findFolders,
      (e) => call(findFolders: e),
    );
  }
}

class _CopyWithStubImpl$Query$FindFolders<TRes>
    implements CopyWith$Query$FindFolders<TRes> {
  _CopyWithStubImpl$Query$FindFolders(this._res);

  TRes _res;

  call({Query$FindFolders$findFolders? findFolders, String? $__typename}) =>
      _res;

  CopyWith$Query$FindFolders$findFolders<TRes> get findFolders =>
      CopyWith$Query$FindFolders$findFolders.stub(_res);
}

const documentNodeQueryFindFolders = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'FindFolders'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'folder_filter')),
          type: NamedTypeNode(
            name: NameNode(value: 'FolderFilterType'),
            isNonNull: false,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'filter')),
          type: NamedTypeNode(
            name: NameNode(value: 'FindFilterType'),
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
            name: NameNode(value: 'findFolders'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'folder_filter'),
                value: VariableNode(name: NameNode(value: 'folder_filter')),
              ),
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: VariableNode(name: NameNode(value: 'filter')),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'count'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'folders'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FragmentSpreadNode(
                        name: NameNode(value: 'FolderRow'),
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
    fragmentDefinitionFolderRow,
  ],
);
Query$FindFolders _parserFn$Query$FindFolders(Map<String, dynamic> data) =>
    Query$FindFolders.fromJson(data);
typedef OnQueryComplete$Query$FindFolders = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$FindFolders?,
);

class Options$Query$FindFolders
    extends graphql.QueryOptions<Query$FindFolders> {
  Options$Query$FindFolders({
    String? operationName,
    Variables$Query$FindFolders? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindFolders? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$FindFolders? onComplete,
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
                 data == null ? null : _parserFn$Query$FindFolders(data),
               ),
         onError: onError,
         document: documentNodeQueryFindFolders,
         parserFn: _parserFn$Query$FindFolders,
       );

  final OnQueryComplete$Query$FindFolders? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$FindFolders
    extends graphql.WatchQueryOptions<Query$FindFolders> {
  WatchOptions$Query$FindFolders({
    String? operationName,
    Variables$Query$FindFolders? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindFolders? typedOptimisticResult,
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
         document: documentNodeQueryFindFolders,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$FindFolders,
       );
}

class FetchMoreOptions$Query$FindFolders extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$FindFolders({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$FindFolders? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryFindFolders,
       );
}

extension ClientExtension$Query$FindFolders on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$FindFolders>> query$FindFolders([
    Options$Query$FindFolders? options,
  ]) async => await this.query(options ?? Options$Query$FindFolders());

  graphql.ObservableQuery<Query$FindFolders> watchQuery$FindFolders([
    WatchOptions$Query$FindFolders? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$FindFolders());

  void writeQuery$FindFolders({
    required Query$FindFolders data,
    Variables$Query$FindFolders? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryFindFolders),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$FindFolders? readQuery$FindFolders({
    Variables$Query$FindFolders? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryFindFolders),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$FindFolders.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$FindFolders> useQuery$FindFolders([
  Options$Query$FindFolders? options,
]) => graphql_flutter.useQuery(options ?? Options$Query$FindFolders());
graphql.ObservableQuery<Query$FindFolders> useWatchQuery$FindFolders([
  WatchOptions$Query$FindFolders? options,
]) =>
    graphql_flutter.useWatchQuery(options ?? WatchOptions$Query$FindFolders());

class Query$FindFolders$Widget
    extends graphql_flutter.Query<Query$FindFolders> {
  Query$FindFolders$Widget({
    widgets.Key? key,
    Options$Query$FindFolders? options,
    required graphql_flutter.QueryBuilder<Query$FindFolders> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$FindFolders(),
         builder: builder,
       );
}

class Query$FindFolders$findFolders {
  Query$FindFolders$findFolders({
    required this.count,
    required this.folders,
    this.$__typename = 'FindFoldersResultType',
  });

  factory Query$FindFolders$findFolders.fromJson(Map<String, dynamic> json) {
    final l$count = json['count'];
    final l$folders = json['folders'];
    final l$$__typename = json['__typename'];
    return Query$FindFolders$findFolders(
      count: (l$count as int),
      folders: (l$folders as List<dynamic>)
          .map((e) => Fragment$FolderRow.fromJson((e as Map<String, dynamic>)))
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final int count;

  final List<Fragment$FolderRow> folders;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$count = count;
    _resultData['count'] = l$count;
    final l$folders = folders;
    _resultData['folders'] = l$folders.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$count = count;
    final l$folders = folders;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$count,
      Object.hashAll(l$folders.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FindFolders$findFolders ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$count = count;
    final lOther$count = other.count;
    if (l$count != lOther$count) {
      return false;
    }
    final l$folders = folders;
    final lOther$folders = other.folders;
    if (l$folders.length != lOther$folders.length) {
      return false;
    }
    for (int i = 0; i < l$folders.length; i++) {
      final l$folders$entry = l$folders[i];
      final lOther$folders$entry = lOther$folders[i];
      if (l$folders$entry != lOther$folders$entry) {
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

extension UtilityExtension$Query$FindFolders$findFolders
    on Query$FindFolders$findFolders {
  CopyWith$Query$FindFolders$findFolders<Query$FindFolders$findFolders>
  get copyWith => CopyWith$Query$FindFolders$findFolders(this, (i) => i);
}

abstract class CopyWith$Query$FindFolders$findFolders<TRes> {
  factory CopyWith$Query$FindFolders$findFolders(
    Query$FindFolders$findFolders instance,
    TRes Function(Query$FindFolders$findFolders) then,
  ) = _CopyWithImpl$Query$FindFolders$findFolders;

  factory CopyWith$Query$FindFolders$findFolders.stub(TRes res) =
      _CopyWithStubImpl$Query$FindFolders$findFolders;

  TRes call({
    int? count,
    List<Fragment$FolderRow>? folders,
    String? $__typename,
  });
  TRes folders(
    Iterable<Fragment$FolderRow> Function(
      Iterable<CopyWith$Fragment$FolderRow<Fragment$FolderRow>>,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$FindFolders$findFolders<TRes>
    implements CopyWith$Query$FindFolders$findFolders<TRes> {
  _CopyWithImpl$Query$FindFolders$findFolders(this._instance, this._then);

  final Query$FindFolders$findFolders _instance;

  final TRes Function(Query$FindFolders$findFolders) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? count = _undefined,
    Object? folders = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FindFolders$findFolders(
      count: count == _undefined || count == null
          ? _instance.count
          : (count as int),
      folders: folders == _undefined || folders == null
          ? _instance.folders
          : (folders as List<Fragment$FolderRow>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes folders(
    Iterable<Fragment$FolderRow> Function(
      Iterable<CopyWith$Fragment$FolderRow<Fragment$FolderRow>>,
    )
    _fn,
  ) => call(
    folders: _fn(
      _instance.folders.map((e) => CopyWith$Fragment$FolderRow(e, (i) => i)),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$FindFolders$findFolders<TRes>
    implements CopyWith$Query$FindFolders$findFolders<TRes> {
  _CopyWithStubImpl$Query$FindFolders$findFolders(this._res);

  TRes _res;

  call({int? count, List<Fragment$FolderRow>? folders, String? $__typename}) =>
      _res;

  folders(_fn) => _res;
}

class Variables$Query$FindFolder {
  factory Variables$Query$FindFolder({required String id}) =>
      Variables$Query$FindFolder._({r'id': id});

  Variables$Query$FindFolder._(this._$data);

  factory Variables$Query$FindFolder.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    return Variables$Query$FindFolder._(result$data);
  }

  Map<String, dynamic> _$data;

  String get id => (_$data['id'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = l$id;
    return result$data;
  }

  CopyWith$Variables$Query$FindFolder<Variables$Query$FindFolder>
  get copyWith => CopyWith$Variables$Query$FindFolder(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$FindFolder ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$id = id;
    return Object.hashAll([l$id]);
  }
}

abstract class CopyWith$Variables$Query$FindFolder<TRes> {
  factory CopyWith$Variables$Query$FindFolder(
    Variables$Query$FindFolder instance,
    TRes Function(Variables$Query$FindFolder) then,
  ) = _CopyWithImpl$Variables$Query$FindFolder;

  factory CopyWith$Variables$Query$FindFolder.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$FindFolder;

  TRes call({String? id});
}

class _CopyWithImpl$Variables$Query$FindFolder<TRes>
    implements CopyWith$Variables$Query$FindFolder<TRes> {
  _CopyWithImpl$Variables$Query$FindFolder(this._instance, this._then);

  final Variables$Query$FindFolder _instance;

  final TRes Function(Variables$Query$FindFolder) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined}) => _then(
    Variables$Query$FindFolder._({
      ..._instance._$data,
      if (id != _undefined && id != null) 'id': (id as String),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$FindFolder<TRes>
    implements CopyWith$Variables$Query$FindFolder<TRes> {
  _CopyWithStubImpl$Variables$Query$FindFolder(this._res);

  TRes _res;

  call({String? id}) => _res;
}

class Query$FindFolder {
  Query$FindFolder({required this.findFolder, this.$__typename = 'Query'});

  factory Query$FindFolder.fromJson(Map<String, dynamic> json) {
    final l$findFolder = json['findFolder'];
    final l$$__typename = json['__typename'];
    return Query$FindFolder(
      findFolder: Fragment$FolderRow.fromJson(
        (l$findFolder as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Fragment$FolderRow findFolder;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findFolder = findFolder;
    _resultData['findFolder'] = l$findFolder.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findFolder = findFolder;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findFolder, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FindFolder || runtimeType != other.runtimeType) {
      return false;
    }
    final l$findFolder = findFolder;
    final lOther$findFolder = other.findFolder;
    if (l$findFolder != lOther$findFolder) {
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

extension UtilityExtension$Query$FindFolder on Query$FindFolder {
  CopyWith$Query$FindFolder<Query$FindFolder> get copyWith =>
      CopyWith$Query$FindFolder(this, (i) => i);
}

abstract class CopyWith$Query$FindFolder<TRes> {
  factory CopyWith$Query$FindFolder(
    Query$FindFolder instance,
    TRes Function(Query$FindFolder) then,
  ) = _CopyWithImpl$Query$FindFolder;

  factory CopyWith$Query$FindFolder.stub(TRes res) =
      _CopyWithStubImpl$Query$FindFolder;

  TRes call({Fragment$FolderRow? findFolder, String? $__typename});
  CopyWith$Fragment$FolderRow<TRes> get findFolder;
}

class _CopyWithImpl$Query$FindFolder<TRes>
    implements CopyWith$Query$FindFolder<TRes> {
  _CopyWithImpl$Query$FindFolder(this._instance, this._then);

  final Query$FindFolder _instance;

  final TRes Function(Query$FindFolder) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findFolder = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FindFolder(
      findFolder: findFolder == _undefined || findFolder == null
          ? _instance.findFolder
          : (findFolder as Fragment$FolderRow),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$FolderRow<TRes> get findFolder {
    final local$findFolder = _instance.findFolder;
    return CopyWith$Fragment$FolderRow(
      local$findFolder,
      (e) => call(findFolder: e),
    );
  }
}

class _CopyWithStubImpl$Query$FindFolder<TRes>
    implements CopyWith$Query$FindFolder<TRes> {
  _CopyWithStubImpl$Query$FindFolder(this._res);

  TRes _res;

  call({Fragment$FolderRow? findFolder, String? $__typename}) => _res;

  CopyWith$Fragment$FolderRow<TRes> get findFolder =>
      CopyWith$Fragment$FolderRow.stub(_res);
}

const documentNodeQueryFindFolder = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'FindFolder'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'id')),
          type: NamedTypeNode(name: NameNode(value: 'ID'), isNonNull: true),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'findFolder'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'id'),
                value: VariableNode(name: NameNode(value: 'id')),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FragmentSpreadNode(
                  name: NameNode(value: 'FolderRow'),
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
    fragmentDefinitionFolderRow,
  ],
);
Query$FindFolder _parserFn$Query$FindFolder(Map<String, dynamic> data) =>
    Query$FindFolder.fromJson(data);
typedef OnQueryComplete$Query$FindFolder = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$FindFolder?,
);

class Options$Query$FindFolder extends graphql.QueryOptions<Query$FindFolder> {
  Options$Query$FindFolder({
    String? operationName,
    required Variables$Query$FindFolder variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindFolder? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$FindFolder? onComplete,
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
                 data == null ? null : _parserFn$Query$FindFolder(data),
               ),
         onError: onError,
         document: documentNodeQueryFindFolder,
         parserFn: _parserFn$Query$FindFolder,
       );

  final OnQueryComplete$Query$FindFolder? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$FindFolder
    extends graphql.WatchQueryOptions<Query$FindFolder> {
  WatchOptions$Query$FindFolder({
    String? operationName,
    required Variables$Query$FindFolder variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindFolder? typedOptimisticResult,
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
         document: documentNodeQueryFindFolder,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$FindFolder,
       );
}

class FetchMoreOptions$Query$FindFolder extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$FindFolder({
    required graphql.UpdateQuery updateQuery,
    required Variables$Query$FindFolder variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables.toJson(),
         document: documentNodeQueryFindFolder,
       );
}

extension ClientExtension$Query$FindFolder on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$FindFolder>> query$FindFolder(
    Options$Query$FindFolder options,
  ) async => await this.query(options);

  graphql.ObservableQuery<Query$FindFolder> watchQuery$FindFolder(
    WatchOptions$Query$FindFolder options,
  ) => this.watchQuery(options);

  void writeQuery$FindFolder({
    required Query$FindFolder data,
    required Variables$Query$FindFolder variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryFindFolder),
      variables: variables.toJson(),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$FindFolder? readQuery$FindFolder({
    required Variables$Query$FindFolder variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryFindFolder),
        variables: variables.toJson(),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$FindFolder.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$FindFolder> useQuery$FindFolder(
  Options$Query$FindFolder options,
) => graphql_flutter.useQuery(options);
graphql.ObservableQuery<Query$FindFolder> useWatchQuery$FindFolder(
  WatchOptions$Query$FindFolder options,
) => graphql_flutter.useWatchQuery(options);

class Query$FindFolder$Widget extends graphql_flutter.Query<Query$FindFolder> {
  Query$FindFolder$Widget({
    widgets.Key? key,
    required Options$Query$FindFolder options,
    required graphql_flutter.QueryBuilder<Query$FindFolder> builder,
  }) : super(key: key, options: options, builder: builder);
}
