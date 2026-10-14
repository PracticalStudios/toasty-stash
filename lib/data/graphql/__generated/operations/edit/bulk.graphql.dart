import '../../schema/types/filters.graphql.dart';
import '../../schema/types/gallery-chapter.graphql.dart';
import '../../schema/types/gallery.graphql.dart';
import '../../schema/types/group.graphql.dart';
import '../../schema/types/image.graphql.dart';
import '../../schema/types/performer.graphql.dart';
import '../../schema/types/scene.graphql.dart';
import '../../schema/types/studio.graphql.dart';
import '../../schema/types/tag.graphql.dart';

import 'dart:async';

import 'edit.graphql.dart';

import 'package:flutter/widgets.dart' as widgets;
import 'package:gql/ast.dart';
import 'package:graphql/client.dart' as graphql;
import 'package:graphql_flutter/graphql_flutter.dart' as graphql_flutter;

class Fragment$ChapterEdit {
  Fragment$ChapterEdit({
    required this.id,
    required this.title,
    required this.image_index,
    this.$__typename = 'GalleryChapter',
  });

  factory Fragment$ChapterEdit.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$title = json['title'];
    final l$image_index = json['image_index'];
    final l$$__typename = json['__typename'];
    return Fragment$ChapterEdit(
      id: (l$id as String),
      title: (l$title as String),
      image_index: (l$image_index as int),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String title;

  final int image_index;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$title = title;
    _resultData['title'] = l$title;
    final l$image_index = image_index;
    _resultData['image_index'] = l$image_index;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$title = title;
    final l$image_index = image_index;
    final l$$__typename = $__typename;
    return Object.hashAll([l$id, l$title, l$image_index, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$ChapterEdit || runtimeType != other.runtimeType) {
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
    final l$image_index = image_index;
    final lOther$image_index = other.image_index;
    if (l$image_index != lOther$image_index) {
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

extension UtilityExtension$Fragment$ChapterEdit on Fragment$ChapterEdit {
  CopyWith$Fragment$ChapterEdit<Fragment$ChapterEdit> get copyWith =>
      CopyWith$Fragment$ChapterEdit(this, (i) => i);
}

abstract class CopyWith$Fragment$ChapterEdit<TRes> {
  factory CopyWith$Fragment$ChapterEdit(
    Fragment$ChapterEdit instance,
    TRes Function(Fragment$ChapterEdit) then,
  ) = _CopyWithImpl$Fragment$ChapterEdit;

  factory CopyWith$Fragment$ChapterEdit.stub(TRes res) =
      _CopyWithStubImpl$Fragment$ChapterEdit;

  TRes call({String? id, String? title, int? image_index, String? $__typename});
}

class _CopyWithImpl$Fragment$ChapterEdit<TRes>
    implements CopyWith$Fragment$ChapterEdit<TRes> {
  _CopyWithImpl$Fragment$ChapterEdit(this._instance, this._then);

  final Fragment$ChapterEdit _instance;

  final TRes Function(Fragment$ChapterEdit) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? title = _undefined,
    Object? image_index = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$ChapterEdit(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      title: title == _undefined || title == null
          ? _instance.title
          : (title as String),
      image_index: image_index == _undefined || image_index == null
          ? _instance.image_index
          : (image_index as int),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$ChapterEdit<TRes>
    implements CopyWith$Fragment$ChapterEdit<TRes> {
  _CopyWithStubImpl$Fragment$ChapterEdit(this._res);

  TRes _res;

  call({String? id, String? title, int? image_index, String? $__typename}) =>
      _res;
}

const fragmentDefinitionChapterEdit = FragmentDefinitionNode(
  name: NameNode(value: 'ChapterEdit'),
  typeCondition: TypeConditionNode(
    on: NamedTypeNode(
      name: NameNode(value: 'GalleryChapter'),
      isNonNull: false,
    ),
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
        name: NameNode(value: 'title'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'image_index'),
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
);
const documentNodeFragmentChapterEdit = DocumentNode(
  definitions: [fragmentDefinitionChapterEdit],
);

extension ClientExtension$Fragment$ChapterEdit on graphql.GraphQLClient {
  void writeFragment$ChapterEdit({
    required Fragment$ChapterEdit data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'ChapterEdit',
        document: documentNodeFragmentChapterEdit,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$ChapterEdit? readFragment$ChapterEdit({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'ChapterEdit',
          document: documentNodeFragmentChapterEdit,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$ChapterEdit.fromJson(result);
  }
}

class Variables$Query$BulkSceneIds {
  factory Variables$Query$BulkSceneIds({
    Input$FindFilterType? filter,
    Input$SceneFilterType? scene_filter,
  }) => Variables$Query$BulkSceneIds._({
    if (filter != null) r'filter': filter,
    if (scene_filter != null) r'scene_filter': scene_filter,
  });

  Variables$Query$BulkSceneIds._(this._$data);

  factory Variables$Query$BulkSceneIds.fromJson(Map<String, dynamic> data) {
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
    return Variables$Query$BulkSceneIds._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$FindFilterType? get filter =>
      (_$data['filter'] as Input$FindFilterType?);

  Input$SceneFilterType? get scene_filter =>
      (_$data['scene_filter'] as Input$SceneFilterType?);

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
    return result$data;
  }

  CopyWith$Variables$Query$BulkSceneIds<Variables$Query$BulkSceneIds>
  get copyWith => CopyWith$Variables$Query$BulkSceneIds(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$BulkSceneIds ||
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
    return true;
  }

  @override
  int get hashCode {
    final l$filter = filter;
    final l$scene_filter = scene_filter;
    return Object.hashAll([
      _$data.containsKey('filter') ? l$filter : const {},
      _$data.containsKey('scene_filter') ? l$scene_filter : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$BulkSceneIds<TRes> {
  factory CopyWith$Variables$Query$BulkSceneIds(
    Variables$Query$BulkSceneIds instance,
    TRes Function(Variables$Query$BulkSceneIds) then,
  ) = _CopyWithImpl$Variables$Query$BulkSceneIds;

  factory CopyWith$Variables$Query$BulkSceneIds.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$BulkSceneIds;

  TRes call({
    Input$FindFilterType? filter,
    Input$SceneFilterType? scene_filter,
  });
}

class _CopyWithImpl$Variables$Query$BulkSceneIds<TRes>
    implements CopyWith$Variables$Query$BulkSceneIds<TRes> {
  _CopyWithImpl$Variables$Query$BulkSceneIds(this._instance, this._then);

  final Variables$Query$BulkSceneIds _instance;

  final TRes Function(Variables$Query$BulkSceneIds) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? filter = _undefined, Object? scene_filter = _undefined}) =>
      _then(
        Variables$Query$BulkSceneIds._({
          ..._instance._$data,
          if (filter != _undefined) 'filter': (filter as Input$FindFilterType?),
          if (scene_filter != _undefined)
            'scene_filter': (scene_filter as Input$SceneFilterType?),
        }),
      );
}

class _CopyWithStubImpl$Variables$Query$BulkSceneIds<TRes>
    implements CopyWith$Variables$Query$BulkSceneIds<TRes> {
  _CopyWithStubImpl$Variables$Query$BulkSceneIds(this._res);

  TRes _res;

  call({Input$FindFilterType? filter, Input$SceneFilterType? scene_filter}) =>
      _res;
}

class Query$BulkSceneIds {
  Query$BulkSceneIds({required this.findScenes, this.$__typename = 'Query'});

  factory Query$BulkSceneIds.fromJson(Map<String, dynamic> json) {
    final l$findScenes = json['findScenes'];
    final l$$__typename = json['__typename'];
    return Query$BulkSceneIds(
      findScenes: Query$BulkSceneIds$findScenes.fromJson(
        (l$findScenes as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$BulkSceneIds$findScenes findScenes;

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
    if (other is! Query$BulkSceneIds || runtimeType != other.runtimeType) {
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

extension UtilityExtension$Query$BulkSceneIds on Query$BulkSceneIds {
  CopyWith$Query$BulkSceneIds<Query$BulkSceneIds> get copyWith =>
      CopyWith$Query$BulkSceneIds(this, (i) => i);
}

abstract class CopyWith$Query$BulkSceneIds<TRes> {
  factory CopyWith$Query$BulkSceneIds(
    Query$BulkSceneIds instance,
    TRes Function(Query$BulkSceneIds) then,
  ) = _CopyWithImpl$Query$BulkSceneIds;

  factory CopyWith$Query$BulkSceneIds.stub(TRes res) =
      _CopyWithStubImpl$Query$BulkSceneIds;

  TRes call({Query$BulkSceneIds$findScenes? findScenes, String? $__typename});
  CopyWith$Query$BulkSceneIds$findScenes<TRes> get findScenes;
}

class _CopyWithImpl$Query$BulkSceneIds<TRes>
    implements CopyWith$Query$BulkSceneIds<TRes> {
  _CopyWithImpl$Query$BulkSceneIds(this._instance, this._then);

  final Query$BulkSceneIds _instance;

  final TRes Function(Query$BulkSceneIds) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findScenes = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$BulkSceneIds(
      findScenes: findScenes == _undefined || findScenes == null
          ? _instance.findScenes
          : (findScenes as Query$BulkSceneIds$findScenes),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$BulkSceneIds$findScenes<TRes> get findScenes {
    final local$findScenes = _instance.findScenes;
    return CopyWith$Query$BulkSceneIds$findScenes(
      local$findScenes,
      (e) => call(findScenes: e),
    );
  }
}

class _CopyWithStubImpl$Query$BulkSceneIds<TRes>
    implements CopyWith$Query$BulkSceneIds<TRes> {
  _CopyWithStubImpl$Query$BulkSceneIds(this._res);

  TRes _res;

  call({Query$BulkSceneIds$findScenes? findScenes, String? $__typename}) =>
      _res;

  CopyWith$Query$BulkSceneIds$findScenes<TRes> get findScenes =>
      CopyWith$Query$BulkSceneIds$findScenes.stub(_res);
}

const documentNodeQueryBulkSceneIds = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'BulkSceneIds'),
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
Query$BulkSceneIds _parserFn$Query$BulkSceneIds(Map<String, dynamic> data) =>
    Query$BulkSceneIds.fromJson(data);
typedef OnQueryComplete$Query$BulkSceneIds = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$BulkSceneIds?,
);

class Options$Query$BulkSceneIds
    extends graphql.QueryOptions<Query$BulkSceneIds> {
  Options$Query$BulkSceneIds({
    String? operationName,
    Variables$Query$BulkSceneIds? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$BulkSceneIds? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$BulkSceneIds? onComplete,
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
                 data == null ? null : _parserFn$Query$BulkSceneIds(data),
               ),
         onError: onError,
         document: documentNodeQueryBulkSceneIds,
         parserFn: _parserFn$Query$BulkSceneIds,
       );

  final OnQueryComplete$Query$BulkSceneIds? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$BulkSceneIds
    extends graphql.WatchQueryOptions<Query$BulkSceneIds> {
  WatchOptions$Query$BulkSceneIds({
    String? operationName,
    Variables$Query$BulkSceneIds? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$BulkSceneIds? typedOptimisticResult,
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
         document: documentNodeQueryBulkSceneIds,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$BulkSceneIds,
       );
}

class FetchMoreOptions$Query$BulkSceneIds extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$BulkSceneIds({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$BulkSceneIds? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryBulkSceneIds,
       );
}

extension ClientExtension$Query$BulkSceneIds on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$BulkSceneIds>> query$BulkSceneIds([
    Options$Query$BulkSceneIds? options,
  ]) async => await this.query(options ?? Options$Query$BulkSceneIds());

  graphql.ObservableQuery<Query$BulkSceneIds> watchQuery$BulkSceneIds([
    WatchOptions$Query$BulkSceneIds? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$BulkSceneIds());

  void writeQuery$BulkSceneIds({
    required Query$BulkSceneIds data,
    Variables$Query$BulkSceneIds? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryBulkSceneIds),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$BulkSceneIds? readQuery$BulkSceneIds({
    Variables$Query$BulkSceneIds? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryBulkSceneIds),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$BulkSceneIds.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$BulkSceneIds> useQuery$BulkSceneIds([
  Options$Query$BulkSceneIds? options,
]) => graphql_flutter.useQuery(options ?? Options$Query$BulkSceneIds());
graphql.ObservableQuery<Query$BulkSceneIds> useWatchQuery$BulkSceneIds([
  WatchOptions$Query$BulkSceneIds? options,
]) =>
    graphql_flutter.useWatchQuery(options ?? WatchOptions$Query$BulkSceneIds());

class Query$BulkSceneIds$Widget
    extends graphql_flutter.Query<Query$BulkSceneIds> {
  Query$BulkSceneIds$Widget({
    widgets.Key? key,
    Options$Query$BulkSceneIds? options,
    required graphql_flutter.QueryBuilder<Query$BulkSceneIds> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$BulkSceneIds(),
         builder: builder,
       );
}

class Query$BulkSceneIds$findScenes {
  Query$BulkSceneIds$findScenes({
    required this.count,
    required this.scenes,
    this.$__typename = 'FindScenesResultType',
  });

  factory Query$BulkSceneIds$findScenes.fromJson(Map<String, dynamic> json) {
    final l$count = json['count'];
    final l$scenes = json['scenes'];
    final l$$__typename = json['__typename'];
    return Query$BulkSceneIds$findScenes(
      count: (l$count as int),
      scenes: (l$scenes as List<dynamic>)
          .map(
            (e) => Query$BulkSceneIds$findScenes$scenes.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final int count;

  final List<Query$BulkSceneIds$findScenes$scenes> scenes;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$count = count;
    _resultData['count'] = l$count;
    final l$scenes = scenes;
    _resultData['scenes'] = l$scenes.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$count = count;
    final l$scenes = scenes;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$count,
      Object.hashAll(l$scenes.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$BulkSceneIds$findScenes ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$count = count;
    final lOther$count = other.count;
    if (l$count != lOther$count) {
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

extension UtilityExtension$Query$BulkSceneIds$findScenes
    on Query$BulkSceneIds$findScenes {
  CopyWith$Query$BulkSceneIds$findScenes<Query$BulkSceneIds$findScenes>
  get copyWith => CopyWith$Query$BulkSceneIds$findScenes(this, (i) => i);
}

abstract class CopyWith$Query$BulkSceneIds$findScenes<TRes> {
  factory CopyWith$Query$BulkSceneIds$findScenes(
    Query$BulkSceneIds$findScenes instance,
    TRes Function(Query$BulkSceneIds$findScenes) then,
  ) = _CopyWithImpl$Query$BulkSceneIds$findScenes;

  factory CopyWith$Query$BulkSceneIds$findScenes.stub(TRes res) =
      _CopyWithStubImpl$Query$BulkSceneIds$findScenes;

  TRes call({
    int? count,
    List<Query$BulkSceneIds$findScenes$scenes>? scenes,
    String? $__typename,
  });
  TRes scenes(
    Iterable<Query$BulkSceneIds$findScenes$scenes> Function(
      Iterable<
        CopyWith$Query$BulkSceneIds$findScenes$scenes<
          Query$BulkSceneIds$findScenes$scenes
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$BulkSceneIds$findScenes<TRes>
    implements CopyWith$Query$BulkSceneIds$findScenes<TRes> {
  _CopyWithImpl$Query$BulkSceneIds$findScenes(this._instance, this._then);

  final Query$BulkSceneIds$findScenes _instance;

  final TRes Function(Query$BulkSceneIds$findScenes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? count = _undefined,
    Object? scenes = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$BulkSceneIds$findScenes(
      count: count == _undefined || count == null
          ? _instance.count
          : (count as int),
      scenes: scenes == _undefined || scenes == null
          ? _instance.scenes
          : (scenes as List<Query$BulkSceneIds$findScenes$scenes>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes scenes(
    Iterable<Query$BulkSceneIds$findScenes$scenes> Function(
      Iterable<
        CopyWith$Query$BulkSceneIds$findScenes$scenes<
          Query$BulkSceneIds$findScenes$scenes
        >
      >,
    )
    _fn,
  ) => call(
    scenes: _fn(
      _instance.scenes.map(
        (e) => CopyWith$Query$BulkSceneIds$findScenes$scenes(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$BulkSceneIds$findScenes<TRes>
    implements CopyWith$Query$BulkSceneIds$findScenes<TRes> {
  _CopyWithStubImpl$Query$BulkSceneIds$findScenes(this._res);

  TRes _res;

  call({
    int? count,
    List<Query$BulkSceneIds$findScenes$scenes>? scenes,
    String? $__typename,
  }) => _res;

  scenes(_fn) => _res;
}

class Query$BulkSceneIds$findScenes$scenes {
  Query$BulkSceneIds$findScenes$scenes({
    required this.id,
    this.$__typename = 'Scene',
  });

  factory Query$BulkSceneIds$findScenes$scenes.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Query$BulkSceneIds$findScenes$scenes(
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
    if (other is! Query$BulkSceneIds$findScenes$scenes ||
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

extension UtilityExtension$Query$BulkSceneIds$findScenes$scenes
    on Query$BulkSceneIds$findScenes$scenes {
  CopyWith$Query$BulkSceneIds$findScenes$scenes<
    Query$BulkSceneIds$findScenes$scenes
  >
  get copyWith => CopyWith$Query$BulkSceneIds$findScenes$scenes(this, (i) => i);
}

abstract class CopyWith$Query$BulkSceneIds$findScenes$scenes<TRes> {
  factory CopyWith$Query$BulkSceneIds$findScenes$scenes(
    Query$BulkSceneIds$findScenes$scenes instance,
    TRes Function(Query$BulkSceneIds$findScenes$scenes) then,
  ) = _CopyWithImpl$Query$BulkSceneIds$findScenes$scenes;

  factory CopyWith$Query$BulkSceneIds$findScenes$scenes.stub(TRes res) =
      _CopyWithStubImpl$Query$BulkSceneIds$findScenes$scenes;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Query$BulkSceneIds$findScenes$scenes<TRes>
    implements CopyWith$Query$BulkSceneIds$findScenes$scenes<TRes> {
  _CopyWithImpl$Query$BulkSceneIds$findScenes$scenes(
    this._instance,
    this._then,
  );

  final Query$BulkSceneIds$findScenes$scenes _instance;

  final TRes Function(Query$BulkSceneIds$findScenes$scenes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$BulkSceneIds$findScenes$scenes(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Query$BulkSceneIds$findScenes$scenes<TRes>
    implements CopyWith$Query$BulkSceneIds$findScenes$scenes<TRes> {
  _CopyWithStubImpl$Query$BulkSceneIds$findScenes$scenes(this._res);

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}

class Variables$Query$BulkImageIds {
  factory Variables$Query$BulkImageIds({
    Input$FindFilterType? filter,
    Input$ImageFilterType? image_filter,
  }) => Variables$Query$BulkImageIds._({
    if (filter != null) r'filter': filter,
    if (image_filter != null) r'image_filter': image_filter,
  });

  Variables$Query$BulkImageIds._(this._$data);

  factory Variables$Query$BulkImageIds.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('filter')) {
      final l$filter = data['filter'];
      result$data['filter'] = l$filter == null
          ? null
          : Input$FindFilterType.fromJson((l$filter as Map<String, dynamic>));
    }
    if (data.containsKey('image_filter')) {
      final l$image_filter = data['image_filter'];
      result$data['image_filter'] = l$image_filter == null
          ? null
          : Input$ImageFilterType.fromJson(
              (l$image_filter as Map<String, dynamic>),
            );
    }
    return Variables$Query$BulkImageIds._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$FindFilterType? get filter =>
      (_$data['filter'] as Input$FindFilterType?);

  Input$ImageFilterType? get image_filter =>
      (_$data['image_filter'] as Input$ImageFilterType?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('filter')) {
      final l$filter = filter;
      result$data['filter'] = l$filter?.toJson();
    }
    if (_$data.containsKey('image_filter')) {
      final l$image_filter = image_filter;
      result$data['image_filter'] = l$image_filter?.toJson();
    }
    return result$data;
  }

  CopyWith$Variables$Query$BulkImageIds<Variables$Query$BulkImageIds>
  get copyWith => CopyWith$Variables$Query$BulkImageIds(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$BulkImageIds ||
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
    final l$image_filter = image_filter;
    final lOther$image_filter = other.image_filter;
    if (_$data.containsKey('image_filter') !=
        other._$data.containsKey('image_filter')) {
      return false;
    }
    if (l$image_filter != lOther$image_filter) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$filter = filter;
    final l$image_filter = image_filter;
    return Object.hashAll([
      _$data.containsKey('filter') ? l$filter : const {},
      _$data.containsKey('image_filter') ? l$image_filter : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$BulkImageIds<TRes> {
  factory CopyWith$Variables$Query$BulkImageIds(
    Variables$Query$BulkImageIds instance,
    TRes Function(Variables$Query$BulkImageIds) then,
  ) = _CopyWithImpl$Variables$Query$BulkImageIds;

  factory CopyWith$Variables$Query$BulkImageIds.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$BulkImageIds;

  TRes call({
    Input$FindFilterType? filter,
    Input$ImageFilterType? image_filter,
  });
}

class _CopyWithImpl$Variables$Query$BulkImageIds<TRes>
    implements CopyWith$Variables$Query$BulkImageIds<TRes> {
  _CopyWithImpl$Variables$Query$BulkImageIds(this._instance, this._then);

  final Variables$Query$BulkImageIds _instance;

  final TRes Function(Variables$Query$BulkImageIds) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? filter = _undefined, Object? image_filter = _undefined}) =>
      _then(
        Variables$Query$BulkImageIds._({
          ..._instance._$data,
          if (filter != _undefined) 'filter': (filter as Input$FindFilterType?),
          if (image_filter != _undefined)
            'image_filter': (image_filter as Input$ImageFilterType?),
        }),
      );
}

class _CopyWithStubImpl$Variables$Query$BulkImageIds<TRes>
    implements CopyWith$Variables$Query$BulkImageIds<TRes> {
  _CopyWithStubImpl$Variables$Query$BulkImageIds(this._res);

  TRes _res;

  call({Input$FindFilterType? filter, Input$ImageFilterType? image_filter}) =>
      _res;
}

class Query$BulkImageIds {
  Query$BulkImageIds({required this.findImages, this.$__typename = 'Query'});

  factory Query$BulkImageIds.fromJson(Map<String, dynamic> json) {
    final l$findImages = json['findImages'];
    final l$$__typename = json['__typename'];
    return Query$BulkImageIds(
      findImages: Query$BulkImageIds$findImages.fromJson(
        (l$findImages as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$BulkImageIds$findImages findImages;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findImages = findImages;
    _resultData['findImages'] = l$findImages.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findImages = findImages;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findImages, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$BulkImageIds || runtimeType != other.runtimeType) {
      return false;
    }
    final l$findImages = findImages;
    final lOther$findImages = other.findImages;
    if (l$findImages != lOther$findImages) {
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

extension UtilityExtension$Query$BulkImageIds on Query$BulkImageIds {
  CopyWith$Query$BulkImageIds<Query$BulkImageIds> get copyWith =>
      CopyWith$Query$BulkImageIds(this, (i) => i);
}

abstract class CopyWith$Query$BulkImageIds<TRes> {
  factory CopyWith$Query$BulkImageIds(
    Query$BulkImageIds instance,
    TRes Function(Query$BulkImageIds) then,
  ) = _CopyWithImpl$Query$BulkImageIds;

  factory CopyWith$Query$BulkImageIds.stub(TRes res) =
      _CopyWithStubImpl$Query$BulkImageIds;

  TRes call({Query$BulkImageIds$findImages? findImages, String? $__typename});
  CopyWith$Query$BulkImageIds$findImages<TRes> get findImages;
}

class _CopyWithImpl$Query$BulkImageIds<TRes>
    implements CopyWith$Query$BulkImageIds<TRes> {
  _CopyWithImpl$Query$BulkImageIds(this._instance, this._then);

  final Query$BulkImageIds _instance;

  final TRes Function(Query$BulkImageIds) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findImages = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$BulkImageIds(
      findImages: findImages == _undefined || findImages == null
          ? _instance.findImages
          : (findImages as Query$BulkImageIds$findImages),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$BulkImageIds$findImages<TRes> get findImages {
    final local$findImages = _instance.findImages;
    return CopyWith$Query$BulkImageIds$findImages(
      local$findImages,
      (e) => call(findImages: e),
    );
  }
}

class _CopyWithStubImpl$Query$BulkImageIds<TRes>
    implements CopyWith$Query$BulkImageIds<TRes> {
  _CopyWithStubImpl$Query$BulkImageIds(this._res);

  TRes _res;

  call({Query$BulkImageIds$findImages? findImages, String? $__typename}) =>
      _res;

  CopyWith$Query$BulkImageIds$findImages<TRes> get findImages =>
      CopyWith$Query$BulkImageIds$findImages.stub(_res);
}

const documentNodeQueryBulkImageIds = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'BulkImageIds'),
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
          variable: VariableNode(name: NameNode(value: 'image_filter')),
          type: NamedTypeNode(
            name: NameNode(value: 'ImageFilterType'),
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
            name: NameNode(value: 'findImages'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: VariableNode(name: NameNode(value: 'filter')),
              ),
              ArgumentNode(
                name: NameNode(value: 'image_filter'),
                value: VariableNode(name: NameNode(value: 'image_filter')),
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
                  name: NameNode(value: 'images'),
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
Query$BulkImageIds _parserFn$Query$BulkImageIds(Map<String, dynamic> data) =>
    Query$BulkImageIds.fromJson(data);
typedef OnQueryComplete$Query$BulkImageIds = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$BulkImageIds?,
);

class Options$Query$BulkImageIds
    extends graphql.QueryOptions<Query$BulkImageIds> {
  Options$Query$BulkImageIds({
    String? operationName,
    Variables$Query$BulkImageIds? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$BulkImageIds? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$BulkImageIds? onComplete,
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
                 data == null ? null : _parserFn$Query$BulkImageIds(data),
               ),
         onError: onError,
         document: documentNodeQueryBulkImageIds,
         parserFn: _parserFn$Query$BulkImageIds,
       );

  final OnQueryComplete$Query$BulkImageIds? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$BulkImageIds
    extends graphql.WatchQueryOptions<Query$BulkImageIds> {
  WatchOptions$Query$BulkImageIds({
    String? operationName,
    Variables$Query$BulkImageIds? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$BulkImageIds? typedOptimisticResult,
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
         document: documentNodeQueryBulkImageIds,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$BulkImageIds,
       );
}

class FetchMoreOptions$Query$BulkImageIds extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$BulkImageIds({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$BulkImageIds? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryBulkImageIds,
       );
}

extension ClientExtension$Query$BulkImageIds on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$BulkImageIds>> query$BulkImageIds([
    Options$Query$BulkImageIds? options,
  ]) async => await this.query(options ?? Options$Query$BulkImageIds());

  graphql.ObservableQuery<Query$BulkImageIds> watchQuery$BulkImageIds([
    WatchOptions$Query$BulkImageIds? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$BulkImageIds());

  void writeQuery$BulkImageIds({
    required Query$BulkImageIds data,
    Variables$Query$BulkImageIds? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryBulkImageIds),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$BulkImageIds? readQuery$BulkImageIds({
    Variables$Query$BulkImageIds? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryBulkImageIds),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$BulkImageIds.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$BulkImageIds> useQuery$BulkImageIds([
  Options$Query$BulkImageIds? options,
]) => graphql_flutter.useQuery(options ?? Options$Query$BulkImageIds());
graphql.ObservableQuery<Query$BulkImageIds> useWatchQuery$BulkImageIds([
  WatchOptions$Query$BulkImageIds? options,
]) =>
    graphql_flutter.useWatchQuery(options ?? WatchOptions$Query$BulkImageIds());

class Query$BulkImageIds$Widget
    extends graphql_flutter.Query<Query$BulkImageIds> {
  Query$BulkImageIds$Widget({
    widgets.Key? key,
    Options$Query$BulkImageIds? options,
    required graphql_flutter.QueryBuilder<Query$BulkImageIds> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$BulkImageIds(),
         builder: builder,
       );
}

class Query$BulkImageIds$findImages {
  Query$BulkImageIds$findImages({
    required this.count,
    required this.images,
    this.$__typename = 'FindImagesResultType',
  });

  factory Query$BulkImageIds$findImages.fromJson(Map<String, dynamic> json) {
    final l$count = json['count'];
    final l$images = json['images'];
    final l$$__typename = json['__typename'];
    return Query$BulkImageIds$findImages(
      count: (l$count as int),
      images: (l$images as List<dynamic>)
          .map(
            (e) => Query$BulkImageIds$findImages$images.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final int count;

  final List<Query$BulkImageIds$findImages$images> images;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$count = count;
    _resultData['count'] = l$count;
    final l$images = images;
    _resultData['images'] = l$images.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$count = count;
    final l$images = images;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$count,
      Object.hashAll(l$images.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$BulkImageIds$findImages ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$count = count;
    final lOther$count = other.count;
    if (l$count != lOther$count) {
      return false;
    }
    final l$images = images;
    final lOther$images = other.images;
    if (l$images.length != lOther$images.length) {
      return false;
    }
    for (int i = 0; i < l$images.length; i++) {
      final l$images$entry = l$images[i];
      final lOther$images$entry = lOther$images[i];
      if (l$images$entry != lOther$images$entry) {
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

extension UtilityExtension$Query$BulkImageIds$findImages
    on Query$BulkImageIds$findImages {
  CopyWith$Query$BulkImageIds$findImages<Query$BulkImageIds$findImages>
  get copyWith => CopyWith$Query$BulkImageIds$findImages(this, (i) => i);
}

abstract class CopyWith$Query$BulkImageIds$findImages<TRes> {
  factory CopyWith$Query$BulkImageIds$findImages(
    Query$BulkImageIds$findImages instance,
    TRes Function(Query$BulkImageIds$findImages) then,
  ) = _CopyWithImpl$Query$BulkImageIds$findImages;

  factory CopyWith$Query$BulkImageIds$findImages.stub(TRes res) =
      _CopyWithStubImpl$Query$BulkImageIds$findImages;

  TRes call({
    int? count,
    List<Query$BulkImageIds$findImages$images>? images,
    String? $__typename,
  });
  TRes images(
    Iterable<Query$BulkImageIds$findImages$images> Function(
      Iterable<
        CopyWith$Query$BulkImageIds$findImages$images<
          Query$BulkImageIds$findImages$images
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$BulkImageIds$findImages<TRes>
    implements CopyWith$Query$BulkImageIds$findImages<TRes> {
  _CopyWithImpl$Query$BulkImageIds$findImages(this._instance, this._then);

  final Query$BulkImageIds$findImages _instance;

  final TRes Function(Query$BulkImageIds$findImages) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? count = _undefined,
    Object? images = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$BulkImageIds$findImages(
      count: count == _undefined || count == null
          ? _instance.count
          : (count as int),
      images: images == _undefined || images == null
          ? _instance.images
          : (images as List<Query$BulkImageIds$findImages$images>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes images(
    Iterable<Query$BulkImageIds$findImages$images> Function(
      Iterable<
        CopyWith$Query$BulkImageIds$findImages$images<
          Query$BulkImageIds$findImages$images
        >
      >,
    )
    _fn,
  ) => call(
    images: _fn(
      _instance.images.map(
        (e) => CopyWith$Query$BulkImageIds$findImages$images(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$BulkImageIds$findImages<TRes>
    implements CopyWith$Query$BulkImageIds$findImages<TRes> {
  _CopyWithStubImpl$Query$BulkImageIds$findImages(this._res);

  TRes _res;

  call({
    int? count,
    List<Query$BulkImageIds$findImages$images>? images,
    String? $__typename,
  }) => _res;

  images(_fn) => _res;
}

class Query$BulkImageIds$findImages$images {
  Query$BulkImageIds$findImages$images({
    required this.id,
    this.$__typename = 'Image',
  });

  factory Query$BulkImageIds$findImages$images.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Query$BulkImageIds$findImages$images(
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
    if (other is! Query$BulkImageIds$findImages$images ||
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

extension UtilityExtension$Query$BulkImageIds$findImages$images
    on Query$BulkImageIds$findImages$images {
  CopyWith$Query$BulkImageIds$findImages$images<
    Query$BulkImageIds$findImages$images
  >
  get copyWith => CopyWith$Query$BulkImageIds$findImages$images(this, (i) => i);
}

abstract class CopyWith$Query$BulkImageIds$findImages$images<TRes> {
  factory CopyWith$Query$BulkImageIds$findImages$images(
    Query$BulkImageIds$findImages$images instance,
    TRes Function(Query$BulkImageIds$findImages$images) then,
  ) = _CopyWithImpl$Query$BulkImageIds$findImages$images;

  factory CopyWith$Query$BulkImageIds$findImages$images.stub(TRes res) =
      _CopyWithStubImpl$Query$BulkImageIds$findImages$images;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Query$BulkImageIds$findImages$images<TRes>
    implements CopyWith$Query$BulkImageIds$findImages$images<TRes> {
  _CopyWithImpl$Query$BulkImageIds$findImages$images(
    this._instance,
    this._then,
  );

  final Query$BulkImageIds$findImages$images _instance;

  final TRes Function(Query$BulkImageIds$findImages$images) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$BulkImageIds$findImages$images(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Query$BulkImageIds$findImages$images<TRes>
    implements CopyWith$Query$BulkImageIds$findImages$images<TRes> {
  _CopyWithStubImpl$Query$BulkImageIds$findImages$images(this._res);

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}

class Variables$Query$BulkGalleryIds {
  factory Variables$Query$BulkGalleryIds({
    Input$FindFilterType? filter,
    Input$GalleryFilterType? gallery_filter,
  }) => Variables$Query$BulkGalleryIds._({
    if (filter != null) r'filter': filter,
    if (gallery_filter != null) r'gallery_filter': gallery_filter,
  });

  Variables$Query$BulkGalleryIds._(this._$data);

  factory Variables$Query$BulkGalleryIds.fromJson(Map<String, dynamic> data) {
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
    return Variables$Query$BulkGalleryIds._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$FindFilterType? get filter =>
      (_$data['filter'] as Input$FindFilterType?);

  Input$GalleryFilterType? get gallery_filter =>
      (_$data['gallery_filter'] as Input$GalleryFilterType?);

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
    return result$data;
  }

  CopyWith$Variables$Query$BulkGalleryIds<Variables$Query$BulkGalleryIds>
  get copyWith => CopyWith$Variables$Query$BulkGalleryIds(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$BulkGalleryIds ||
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
    return true;
  }

  @override
  int get hashCode {
    final l$filter = filter;
    final l$gallery_filter = gallery_filter;
    return Object.hashAll([
      _$data.containsKey('filter') ? l$filter : const {},
      _$data.containsKey('gallery_filter') ? l$gallery_filter : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$BulkGalleryIds<TRes> {
  factory CopyWith$Variables$Query$BulkGalleryIds(
    Variables$Query$BulkGalleryIds instance,
    TRes Function(Variables$Query$BulkGalleryIds) then,
  ) = _CopyWithImpl$Variables$Query$BulkGalleryIds;

  factory CopyWith$Variables$Query$BulkGalleryIds.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$BulkGalleryIds;

  TRes call({
    Input$FindFilterType? filter,
    Input$GalleryFilterType? gallery_filter,
  });
}

class _CopyWithImpl$Variables$Query$BulkGalleryIds<TRes>
    implements CopyWith$Variables$Query$BulkGalleryIds<TRes> {
  _CopyWithImpl$Variables$Query$BulkGalleryIds(this._instance, this._then);

  final Variables$Query$BulkGalleryIds _instance;

  final TRes Function(Variables$Query$BulkGalleryIds) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? filter = _undefined,
    Object? gallery_filter = _undefined,
  }) => _then(
    Variables$Query$BulkGalleryIds._({
      ..._instance._$data,
      if (filter != _undefined) 'filter': (filter as Input$FindFilterType?),
      if (gallery_filter != _undefined)
        'gallery_filter': (gallery_filter as Input$GalleryFilterType?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$BulkGalleryIds<TRes>
    implements CopyWith$Variables$Query$BulkGalleryIds<TRes> {
  _CopyWithStubImpl$Variables$Query$BulkGalleryIds(this._res);

  TRes _res;

  call({
    Input$FindFilterType? filter,
    Input$GalleryFilterType? gallery_filter,
  }) => _res;
}

class Query$BulkGalleryIds {
  Query$BulkGalleryIds({
    required this.findGalleries,
    this.$__typename = 'Query',
  });

  factory Query$BulkGalleryIds.fromJson(Map<String, dynamic> json) {
    final l$findGalleries = json['findGalleries'];
    final l$$__typename = json['__typename'];
    return Query$BulkGalleryIds(
      findGalleries: Query$BulkGalleryIds$findGalleries.fromJson(
        (l$findGalleries as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$BulkGalleryIds$findGalleries findGalleries;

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
    if (other is! Query$BulkGalleryIds || runtimeType != other.runtimeType) {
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

extension UtilityExtension$Query$BulkGalleryIds on Query$BulkGalleryIds {
  CopyWith$Query$BulkGalleryIds<Query$BulkGalleryIds> get copyWith =>
      CopyWith$Query$BulkGalleryIds(this, (i) => i);
}

abstract class CopyWith$Query$BulkGalleryIds<TRes> {
  factory CopyWith$Query$BulkGalleryIds(
    Query$BulkGalleryIds instance,
    TRes Function(Query$BulkGalleryIds) then,
  ) = _CopyWithImpl$Query$BulkGalleryIds;

  factory CopyWith$Query$BulkGalleryIds.stub(TRes res) =
      _CopyWithStubImpl$Query$BulkGalleryIds;

  TRes call({
    Query$BulkGalleryIds$findGalleries? findGalleries,
    String? $__typename,
  });
  CopyWith$Query$BulkGalleryIds$findGalleries<TRes> get findGalleries;
}

class _CopyWithImpl$Query$BulkGalleryIds<TRes>
    implements CopyWith$Query$BulkGalleryIds<TRes> {
  _CopyWithImpl$Query$BulkGalleryIds(this._instance, this._then);

  final Query$BulkGalleryIds _instance;

  final TRes Function(Query$BulkGalleryIds) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findGalleries = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$BulkGalleryIds(
      findGalleries: findGalleries == _undefined || findGalleries == null
          ? _instance.findGalleries
          : (findGalleries as Query$BulkGalleryIds$findGalleries),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$BulkGalleryIds$findGalleries<TRes> get findGalleries {
    final local$findGalleries = _instance.findGalleries;
    return CopyWith$Query$BulkGalleryIds$findGalleries(
      local$findGalleries,
      (e) => call(findGalleries: e),
    );
  }
}

class _CopyWithStubImpl$Query$BulkGalleryIds<TRes>
    implements CopyWith$Query$BulkGalleryIds<TRes> {
  _CopyWithStubImpl$Query$BulkGalleryIds(this._res);

  TRes _res;

  call({
    Query$BulkGalleryIds$findGalleries? findGalleries,
    String? $__typename,
  }) => _res;

  CopyWith$Query$BulkGalleryIds$findGalleries<TRes> get findGalleries =>
      CopyWith$Query$BulkGalleryIds$findGalleries.stub(_res);
}

const documentNodeQueryBulkGalleryIds = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'BulkGalleryIds'),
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
Query$BulkGalleryIds _parserFn$Query$BulkGalleryIds(
  Map<String, dynamic> data,
) => Query$BulkGalleryIds.fromJson(data);
typedef OnQueryComplete$Query$BulkGalleryIds = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$BulkGalleryIds?,
);

class Options$Query$BulkGalleryIds
    extends graphql.QueryOptions<Query$BulkGalleryIds> {
  Options$Query$BulkGalleryIds({
    String? operationName,
    Variables$Query$BulkGalleryIds? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$BulkGalleryIds? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$BulkGalleryIds? onComplete,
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
                 data == null ? null : _parserFn$Query$BulkGalleryIds(data),
               ),
         onError: onError,
         document: documentNodeQueryBulkGalleryIds,
         parserFn: _parserFn$Query$BulkGalleryIds,
       );

  final OnQueryComplete$Query$BulkGalleryIds? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$BulkGalleryIds
    extends graphql.WatchQueryOptions<Query$BulkGalleryIds> {
  WatchOptions$Query$BulkGalleryIds({
    String? operationName,
    Variables$Query$BulkGalleryIds? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$BulkGalleryIds? typedOptimisticResult,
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
         document: documentNodeQueryBulkGalleryIds,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$BulkGalleryIds,
       );
}

class FetchMoreOptions$Query$BulkGalleryIds extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$BulkGalleryIds({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$BulkGalleryIds? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryBulkGalleryIds,
       );
}

extension ClientExtension$Query$BulkGalleryIds on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$BulkGalleryIds>> query$BulkGalleryIds([
    Options$Query$BulkGalleryIds? options,
  ]) async => await this.query(options ?? Options$Query$BulkGalleryIds());

  graphql.ObservableQuery<Query$BulkGalleryIds> watchQuery$BulkGalleryIds([
    WatchOptions$Query$BulkGalleryIds? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$BulkGalleryIds());

  void writeQuery$BulkGalleryIds({
    required Query$BulkGalleryIds data,
    Variables$Query$BulkGalleryIds? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryBulkGalleryIds),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$BulkGalleryIds? readQuery$BulkGalleryIds({
    Variables$Query$BulkGalleryIds? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryBulkGalleryIds),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$BulkGalleryIds.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$BulkGalleryIds> useQuery$BulkGalleryIds([
  Options$Query$BulkGalleryIds? options,
]) => graphql_flutter.useQuery(options ?? Options$Query$BulkGalleryIds());
graphql.ObservableQuery<Query$BulkGalleryIds> useWatchQuery$BulkGalleryIds([
  WatchOptions$Query$BulkGalleryIds? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$BulkGalleryIds(),
);

class Query$BulkGalleryIds$Widget
    extends graphql_flutter.Query<Query$BulkGalleryIds> {
  Query$BulkGalleryIds$Widget({
    widgets.Key? key,
    Options$Query$BulkGalleryIds? options,
    required graphql_flutter.QueryBuilder<Query$BulkGalleryIds> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$BulkGalleryIds(),
         builder: builder,
       );
}

class Query$BulkGalleryIds$findGalleries {
  Query$BulkGalleryIds$findGalleries({
    required this.count,
    required this.galleries,
    this.$__typename = 'FindGalleriesResultType',
  });

  factory Query$BulkGalleryIds$findGalleries.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$count = json['count'];
    final l$galleries = json['galleries'];
    final l$$__typename = json['__typename'];
    return Query$BulkGalleryIds$findGalleries(
      count: (l$count as int),
      galleries: (l$galleries as List<dynamic>)
          .map(
            (e) => Query$BulkGalleryIds$findGalleries$galleries.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final int count;

  final List<Query$BulkGalleryIds$findGalleries$galleries> galleries;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$count = count;
    _resultData['count'] = l$count;
    final l$galleries = galleries;
    _resultData['galleries'] = l$galleries.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$count = count;
    final l$galleries = galleries;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$count,
      Object.hashAll(l$galleries.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$BulkGalleryIds$findGalleries ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$count = count;
    final lOther$count = other.count;
    if (l$count != lOther$count) {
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

extension UtilityExtension$Query$BulkGalleryIds$findGalleries
    on Query$BulkGalleryIds$findGalleries {
  CopyWith$Query$BulkGalleryIds$findGalleries<
    Query$BulkGalleryIds$findGalleries
  >
  get copyWith => CopyWith$Query$BulkGalleryIds$findGalleries(this, (i) => i);
}

abstract class CopyWith$Query$BulkGalleryIds$findGalleries<TRes> {
  factory CopyWith$Query$BulkGalleryIds$findGalleries(
    Query$BulkGalleryIds$findGalleries instance,
    TRes Function(Query$BulkGalleryIds$findGalleries) then,
  ) = _CopyWithImpl$Query$BulkGalleryIds$findGalleries;

  factory CopyWith$Query$BulkGalleryIds$findGalleries.stub(TRes res) =
      _CopyWithStubImpl$Query$BulkGalleryIds$findGalleries;

  TRes call({
    int? count,
    List<Query$BulkGalleryIds$findGalleries$galleries>? galleries,
    String? $__typename,
  });
  TRes galleries(
    Iterable<Query$BulkGalleryIds$findGalleries$galleries> Function(
      Iterable<
        CopyWith$Query$BulkGalleryIds$findGalleries$galleries<
          Query$BulkGalleryIds$findGalleries$galleries
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$BulkGalleryIds$findGalleries<TRes>
    implements CopyWith$Query$BulkGalleryIds$findGalleries<TRes> {
  _CopyWithImpl$Query$BulkGalleryIds$findGalleries(this._instance, this._then);

  final Query$BulkGalleryIds$findGalleries _instance;

  final TRes Function(Query$BulkGalleryIds$findGalleries) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? count = _undefined,
    Object? galleries = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$BulkGalleryIds$findGalleries(
      count: count == _undefined || count == null
          ? _instance.count
          : (count as int),
      galleries: galleries == _undefined || galleries == null
          ? _instance.galleries
          : (galleries as List<Query$BulkGalleryIds$findGalleries$galleries>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes galleries(
    Iterable<Query$BulkGalleryIds$findGalleries$galleries> Function(
      Iterable<
        CopyWith$Query$BulkGalleryIds$findGalleries$galleries<
          Query$BulkGalleryIds$findGalleries$galleries
        >
      >,
    )
    _fn,
  ) => call(
    galleries: _fn(
      _instance.galleries.map(
        (e) =>
            CopyWith$Query$BulkGalleryIds$findGalleries$galleries(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$BulkGalleryIds$findGalleries<TRes>
    implements CopyWith$Query$BulkGalleryIds$findGalleries<TRes> {
  _CopyWithStubImpl$Query$BulkGalleryIds$findGalleries(this._res);

  TRes _res;

  call({
    int? count,
    List<Query$BulkGalleryIds$findGalleries$galleries>? galleries,
    String? $__typename,
  }) => _res;

  galleries(_fn) => _res;
}

class Query$BulkGalleryIds$findGalleries$galleries {
  Query$BulkGalleryIds$findGalleries$galleries({
    required this.id,
    this.$__typename = 'Gallery',
  });

  factory Query$BulkGalleryIds$findGalleries$galleries.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Query$BulkGalleryIds$findGalleries$galleries(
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
    if (other is! Query$BulkGalleryIds$findGalleries$galleries ||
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

extension UtilityExtension$Query$BulkGalleryIds$findGalleries$galleries
    on Query$BulkGalleryIds$findGalleries$galleries {
  CopyWith$Query$BulkGalleryIds$findGalleries$galleries<
    Query$BulkGalleryIds$findGalleries$galleries
  >
  get copyWith =>
      CopyWith$Query$BulkGalleryIds$findGalleries$galleries(this, (i) => i);
}

abstract class CopyWith$Query$BulkGalleryIds$findGalleries$galleries<TRes> {
  factory CopyWith$Query$BulkGalleryIds$findGalleries$galleries(
    Query$BulkGalleryIds$findGalleries$galleries instance,
    TRes Function(Query$BulkGalleryIds$findGalleries$galleries) then,
  ) = _CopyWithImpl$Query$BulkGalleryIds$findGalleries$galleries;

  factory CopyWith$Query$BulkGalleryIds$findGalleries$galleries.stub(TRes res) =
      _CopyWithStubImpl$Query$BulkGalleryIds$findGalleries$galleries;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Query$BulkGalleryIds$findGalleries$galleries<TRes>
    implements CopyWith$Query$BulkGalleryIds$findGalleries$galleries<TRes> {
  _CopyWithImpl$Query$BulkGalleryIds$findGalleries$galleries(
    this._instance,
    this._then,
  );

  final Query$BulkGalleryIds$findGalleries$galleries _instance;

  final TRes Function(Query$BulkGalleryIds$findGalleries$galleries) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$BulkGalleryIds$findGalleries$galleries(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Query$BulkGalleryIds$findGalleries$galleries<TRes>
    implements CopyWith$Query$BulkGalleryIds$findGalleries$galleries<TRes> {
  _CopyWithStubImpl$Query$BulkGalleryIds$findGalleries$galleries(this._res);

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}

class Variables$Query$BulkPerformerIds {
  factory Variables$Query$BulkPerformerIds({
    Input$FindFilterType? filter,
    Input$PerformerFilterType? performer_filter,
  }) => Variables$Query$BulkPerformerIds._({
    if (filter != null) r'filter': filter,
    if (performer_filter != null) r'performer_filter': performer_filter,
  });

  Variables$Query$BulkPerformerIds._(this._$data);

  factory Variables$Query$BulkPerformerIds.fromJson(Map<String, dynamic> data) {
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
    return Variables$Query$BulkPerformerIds._(result$data);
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

  CopyWith$Variables$Query$BulkPerformerIds<Variables$Query$BulkPerformerIds>
  get copyWith => CopyWith$Variables$Query$BulkPerformerIds(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$BulkPerformerIds ||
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

abstract class CopyWith$Variables$Query$BulkPerformerIds<TRes> {
  factory CopyWith$Variables$Query$BulkPerformerIds(
    Variables$Query$BulkPerformerIds instance,
    TRes Function(Variables$Query$BulkPerformerIds) then,
  ) = _CopyWithImpl$Variables$Query$BulkPerformerIds;

  factory CopyWith$Variables$Query$BulkPerformerIds.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$BulkPerformerIds;

  TRes call({
    Input$FindFilterType? filter,
    Input$PerformerFilterType? performer_filter,
  });
}

class _CopyWithImpl$Variables$Query$BulkPerformerIds<TRes>
    implements CopyWith$Variables$Query$BulkPerformerIds<TRes> {
  _CopyWithImpl$Variables$Query$BulkPerformerIds(this._instance, this._then);

  final Variables$Query$BulkPerformerIds _instance;

  final TRes Function(Variables$Query$BulkPerformerIds) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? filter = _undefined,
    Object? performer_filter = _undefined,
  }) => _then(
    Variables$Query$BulkPerformerIds._({
      ..._instance._$data,
      if (filter != _undefined) 'filter': (filter as Input$FindFilterType?),
      if (performer_filter != _undefined)
        'performer_filter': (performer_filter as Input$PerformerFilterType?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$BulkPerformerIds<TRes>
    implements CopyWith$Variables$Query$BulkPerformerIds<TRes> {
  _CopyWithStubImpl$Variables$Query$BulkPerformerIds(this._res);

  TRes _res;

  call({
    Input$FindFilterType? filter,
    Input$PerformerFilterType? performer_filter,
  }) => _res;
}

class Query$BulkPerformerIds {
  Query$BulkPerformerIds({
    required this.findPerformers,
    this.$__typename = 'Query',
  });

  factory Query$BulkPerformerIds.fromJson(Map<String, dynamic> json) {
    final l$findPerformers = json['findPerformers'];
    final l$$__typename = json['__typename'];
    return Query$BulkPerformerIds(
      findPerformers: Query$BulkPerformerIds$findPerformers.fromJson(
        (l$findPerformers as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$BulkPerformerIds$findPerformers findPerformers;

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
    if (other is! Query$BulkPerformerIds || runtimeType != other.runtimeType) {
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

extension UtilityExtension$Query$BulkPerformerIds on Query$BulkPerformerIds {
  CopyWith$Query$BulkPerformerIds<Query$BulkPerformerIds> get copyWith =>
      CopyWith$Query$BulkPerformerIds(this, (i) => i);
}

abstract class CopyWith$Query$BulkPerformerIds<TRes> {
  factory CopyWith$Query$BulkPerformerIds(
    Query$BulkPerformerIds instance,
    TRes Function(Query$BulkPerformerIds) then,
  ) = _CopyWithImpl$Query$BulkPerformerIds;

  factory CopyWith$Query$BulkPerformerIds.stub(TRes res) =
      _CopyWithStubImpl$Query$BulkPerformerIds;

  TRes call({
    Query$BulkPerformerIds$findPerformers? findPerformers,
    String? $__typename,
  });
  CopyWith$Query$BulkPerformerIds$findPerformers<TRes> get findPerformers;
}

class _CopyWithImpl$Query$BulkPerformerIds<TRes>
    implements CopyWith$Query$BulkPerformerIds<TRes> {
  _CopyWithImpl$Query$BulkPerformerIds(this._instance, this._then);

  final Query$BulkPerformerIds _instance;

  final TRes Function(Query$BulkPerformerIds) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findPerformers = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$BulkPerformerIds(
      findPerformers: findPerformers == _undefined || findPerformers == null
          ? _instance.findPerformers
          : (findPerformers as Query$BulkPerformerIds$findPerformers),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$BulkPerformerIds$findPerformers<TRes> get findPerformers {
    final local$findPerformers = _instance.findPerformers;
    return CopyWith$Query$BulkPerformerIds$findPerformers(
      local$findPerformers,
      (e) => call(findPerformers: e),
    );
  }
}

class _CopyWithStubImpl$Query$BulkPerformerIds<TRes>
    implements CopyWith$Query$BulkPerformerIds<TRes> {
  _CopyWithStubImpl$Query$BulkPerformerIds(this._res);

  TRes _res;

  call({
    Query$BulkPerformerIds$findPerformers? findPerformers,
    String? $__typename,
  }) => _res;

  CopyWith$Query$BulkPerformerIds$findPerformers<TRes> get findPerformers =>
      CopyWith$Query$BulkPerformerIds$findPerformers.stub(_res);
}

const documentNodeQueryBulkPerformerIds = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'BulkPerformerIds'),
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
                  name: NameNode(value: 'count'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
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
Query$BulkPerformerIds _parserFn$Query$BulkPerformerIds(
  Map<String, dynamic> data,
) => Query$BulkPerformerIds.fromJson(data);
typedef OnQueryComplete$Query$BulkPerformerIds = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$BulkPerformerIds?,
);

class Options$Query$BulkPerformerIds
    extends graphql.QueryOptions<Query$BulkPerformerIds> {
  Options$Query$BulkPerformerIds({
    String? operationName,
    Variables$Query$BulkPerformerIds? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$BulkPerformerIds? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$BulkPerformerIds? onComplete,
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
                 data == null ? null : _parserFn$Query$BulkPerformerIds(data),
               ),
         onError: onError,
         document: documentNodeQueryBulkPerformerIds,
         parserFn: _parserFn$Query$BulkPerformerIds,
       );

  final OnQueryComplete$Query$BulkPerformerIds? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$BulkPerformerIds
    extends graphql.WatchQueryOptions<Query$BulkPerformerIds> {
  WatchOptions$Query$BulkPerformerIds({
    String? operationName,
    Variables$Query$BulkPerformerIds? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$BulkPerformerIds? typedOptimisticResult,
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
         document: documentNodeQueryBulkPerformerIds,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$BulkPerformerIds,
       );
}

class FetchMoreOptions$Query$BulkPerformerIds extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$BulkPerformerIds({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$BulkPerformerIds? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryBulkPerformerIds,
       );
}

extension ClientExtension$Query$BulkPerformerIds on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$BulkPerformerIds>> query$BulkPerformerIds([
    Options$Query$BulkPerformerIds? options,
  ]) async => await this.query(options ?? Options$Query$BulkPerformerIds());

  graphql.ObservableQuery<Query$BulkPerformerIds> watchQuery$BulkPerformerIds([
    WatchOptions$Query$BulkPerformerIds? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$BulkPerformerIds());

  void writeQuery$BulkPerformerIds({
    required Query$BulkPerformerIds data,
    Variables$Query$BulkPerformerIds? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryBulkPerformerIds),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$BulkPerformerIds? readQuery$BulkPerformerIds({
    Variables$Query$BulkPerformerIds? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryBulkPerformerIds,
        ),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$BulkPerformerIds.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$BulkPerformerIds>
useQuery$BulkPerformerIds([Options$Query$BulkPerformerIds? options]) =>
    graphql_flutter.useQuery(options ?? Options$Query$BulkPerformerIds());
graphql.ObservableQuery<Query$BulkPerformerIds> useWatchQuery$BulkPerformerIds([
  WatchOptions$Query$BulkPerformerIds? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$BulkPerformerIds(),
);

class Query$BulkPerformerIds$Widget
    extends graphql_flutter.Query<Query$BulkPerformerIds> {
  Query$BulkPerformerIds$Widget({
    widgets.Key? key,
    Options$Query$BulkPerformerIds? options,
    required graphql_flutter.QueryBuilder<Query$BulkPerformerIds> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$BulkPerformerIds(),
         builder: builder,
       );
}

class Query$BulkPerformerIds$findPerformers {
  Query$BulkPerformerIds$findPerformers({
    required this.count,
    required this.performers,
    this.$__typename = 'FindPerformersResultType',
  });

  factory Query$BulkPerformerIds$findPerformers.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$count = json['count'];
    final l$performers = json['performers'];
    final l$$__typename = json['__typename'];
    return Query$BulkPerformerIds$findPerformers(
      count: (l$count as int),
      performers: (l$performers as List<dynamic>)
          .map(
            (e) => Query$BulkPerformerIds$findPerformers$performers.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final int count;

  final List<Query$BulkPerformerIds$findPerformers$performers> performers;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$count = count;
    _resultData['count'] = l$count;
    final l$performers = performers;
    _resultData['performers'] = l$performers.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$count = count;
    final l$performers = performers;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$count,
      Object.hashAll(l$performers.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$BulkPerformerIds$findPerformers ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$count = count;
    final lOther$count = other.count;
    if (l$count != lOther$count) {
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

extension UtilityExtension$Query$BulkPerformerIds$findPerformers
    on Query$BulkPerformerIds$findPerformers {
  CopyWith$Query$BulkPerformerIds$findPerformers<
    Query$BulkPerformerIds$findPerformers
  >
  get copyWith =>
      CopyWith$Query$BulkPerformerIds$findPerformers(this, (i) => i);
}

abstract class CopyWith$Query$BulkPerformerIds$findPerformers<TRes> {
  factory CopyWith$Query$BulkPerformerIds$findPerformers(
    Query$BulkPerformerIds$findPerformers instance,
    TRes Function(Query$BulkPerformerIds$findPerformers) then,
  ) = _CopyWithImpl$Query$BulkPerformerIds$findPerformers;

  factory CopyWith$Query$BulkPerformerIds$findPerformers.stub(TRes res) =
      _CopyWithStubImpl$Query$BulkPerformerIds$findPerformers;

  TRes call({
    int? count,
    List<Query$BulkPerformerIds$findPerformers$performers>? performers,
    String? $__typename,
  });
  TRes performers(
    Iterable<Query$BulkPerformerIds$findPerformers$performers> Function(
      Iterable<
        CopyWith$Query$BulkPerformerIds$findPerformers$performers<
          Query$BulkPerformerIds$findPerformers$performers
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$BulkPerformerIds$findPerformers<TRes>
    implements CopyWith$Query$BulkPerformerIds$findPerformers<TRes> {
  _CopyWithImpl$Query$BulkPerformerIds$findPerformers(
    this._instance,
    this._then,
  );

  final Query$BulkPerformerIds$findPerformers _instance;

  final TRes Function(Query$BulkPerformerIds$findPerformers) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? count = _undefined,
    Object? performers = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$BulkPerformerIds$findPerformers(
      count: count == _undefined || count == null
          ? _instance.count
          : (count as int),
      performers: performers == _undefined || performers == null
          ? _instance.performers
          : (performers
                as List<Query$BulkPerformerIds$findPerformers$performers>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes performers(
    Iterable<Query$BulkPerformerIds$findPerformers$performers> Function(
      Iterable<
        CopyWith$Query$BulkPerformerIds$findPerformers$performers<
          Query$BulkPerformerIds$findPerformers$performers
        >
      >,
    )
    _fn,
  ) => call(
    performers: _fn(
      _instance.performers.map(
        (e) => CopyWith$Query$BulkPerformerIds$findPerformers$performers(
          e,
          (i) => i,
        ),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$BulkPerformerIds$findPerformers<TRes>
    implements CopyWith$Query$BulkPerformerIds$findPerformers<TRes> {
  _CopyWithStubImpl$Query$BulkPerformerIds$findPerformers(this._res);

  TRes _res;

  call({
    int? count,
    List<Query$BulkPerformerIds$findPerformers$performers>? performers,
    String? $__typename,
  }) => _res;

  performers(_fn) => _res;
}

class Query$BulkPerformerIds$findPerformers$performers {
  Query$BulkPerformerIds$findPerformers$performers({
    required this.id,
    this.$__typename = 'Performer',
  });

  factory Query$BulkPerformerIds$findPerformers$performers.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Query$BulkPerformerIds$findPerformers$performers(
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
    if (other is! Query$BulkPerformerIds$findPerformers$performers ||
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

extension UtilityExtension$Query$BulkPerformerIds$findPerformers$performers
    on Query$BulkPerformerIds$findPerformers$performers {
  CopyWith$Query$BulkPerformerIds$findPerformers$performers<
    Query$BulkPerformerIds$findPerformers$performers
  >
  get copyWith =>
      CopyWith$Query$BulkPerformerIds$findPerformers$performers(this, (i) => i);
}

abstract class CopyWith$Query$BulkPerformerIds$findPerformers$performers<TRes> {
  factory CopyWith$Query$BulkPerformerIds$findPerformers$performers(
    Query$BulkPerformerIds$findPerformers$performers instance,
    TRes Function(Query$BulkPerformerIds$findPerformers$performers) then,
  ) = _CopyWithImpl$Query$BulkPerformerIds$findPerformers$performers;

  factory CopyWith$Query$BulkPerformerIds$findPerformers$performers.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$BulkPerformerIds$findPerformers$performers;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Query$BulkPerformerIds$findPerformers$performers<TRes>
    implements CopyWith$Query$BulkPerformerIds$findPerformers$performers<TRes> {
  _CopyWithImpl$Query$BulkPerformerIds$findPerformers$performers(
    this._instance,
    this._then,
  );

  final Query$BulkPerformerIds$findPerformers$performers _instance;

  final TRes Function(Query$BulkPerformerIds$findPerformers$performers) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$BulkPerformerIds$findPerformers$performers(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Query$BulkPerformerIds$findPerformers$performers<TRes>
    implements CopyWith$Query$BulkPerformerIds$findPerformers$performers<TRes> {
  _CopyWithStubImpl$Query$BulkPerformerIds$findPerformers$performers(this._res);

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}

class Variables$Query$BulkStudioIds {
  factory Variables$Query$BulkStudioIds({
    Input$FindFilterType? filter,
    Input$StudioFilterType? studio_filter,
  }) => Variables$Query$BulkStudioIds._({
    if (filter != null) r'filter': filter,
    if (studio_filter != null) r'studio_filter': studio_filter,
  });

  Variables$Query$BulkStudioIds._(this._$data);

  factory Variables$Query$BulkStudioIds.fromJson(Map<String, dynamic> data) {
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
    return Variables$Query$BulkStudioIds._(result$data);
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

  CopyWith$Variables$Query$BulkStudioIds<Variables$Query$BulkStudioIds>
  get copyWith => CopyWith$Variables$Query$BulkStudioIds(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$BulkStudioIds ||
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

abstract class CopyWith$Variables$Query$BulkStudioIds<TRes> {
  factory CopyWith$Variables$Query$BulkStudioIds(
    Variables$Query$BulkStudioIds instance,
    TRes Function(Variables$Query$BulkStudioIds) then,
  ) = _CopyWithImpl$Variables$Query$BulkStudioIds;

  factory CopyWith$Variables$Query$BulkStudioIds.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$BulkStudioIds;

  TRes call({
    Input$FindFilterType? filter,
    Input$StudioFilterType? studio_filter,
  });
}

class _CopyWithImpl$Variables$Query$BulkStudioIds<TRes>
    implements CopyWith$Variables$Query$BulkStudioIds<TRes> {
  _CopyWithImpl$Variables$Query$BulkStudioIds(this._instance, this._then);

  final Variables$Query$BulkStudioIds _instance;

  final TRes Function(Variables$Query$BulkStudioIds) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? filter = _undefined,
    Object? studio_filter = _undefined,
  }) => _then(
    Variables$Query$BulkStudioIds._({
      ..._instance._$data,
      if (filter != _undefined) 'filter': (filter as Input$FindFilterType?),
      if (studio_filter != _undefined)
        'studio_filter': (studio_filter as Input$StudioFilterType?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$BulkStudioIds<TRes>
    implements CopyWith$Variables$Query$BulkStudioIds<TRes> {
  _CopyWithStubImpl$Variables$Query$BulkStudioIds(this._res);

  TRes _res;

  call({Input$FindFilterType? filter, Input$StudioFilterType? studio_filter}) =>
      _res;
}

class Query$BulkStudioIds {
  Query$BulkStudioIds({required this.findStudios, this.$__typename = 'Query'});

  factory Query$BulkStudioIds.fromJson(Map<String, dynamic> json) {
    final l$findStudios = json['findStudios'];
    final l$$__typename = json['__typename'];
    return Query$BulkStudioIds(
      findStudios: Query$BulkStudioIds$findStudios.fromJson(
        (l$findStudios as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$BulkStudioIds$findStudios findStudios;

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
    if (other is! Query$BulkStudioIds || runtimeType != other.runtimeType) {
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

extension UtilityExtension$Query$BulkStudioIds on Query$BulkStudioIds {
  CopyWith$Query$BulkStudioIds<Query$BulkStudioIds> get copyWith =>
      CopyWith$Query$BulkStudioIds(this, (i) => i);
}

abstract class CopyWith$Query$BulkStudioIds<TRes> {
  factory CopyWith$Query$BulkStudioIds(
    Query$BulkStudioIds instance,
    TRes Function(Query$BulkStudioIds) then,
  ) = _CopyWithImpl$Query$BulkStudioIds;

  factory CopyWith$Query$BulkStudioIds.stub(TRes res) =
      _CopyWithStubImpl$Query$BulkStudioIds;

  TRes call({
    Query$BulkStudioIds$findStudios? findStudios,
    String? $__typename,
  });
  CopyWith$Query$BulkStudioIds$findStudios<TRes> get findStudios;
}

class _CopyWithImpl$Query$BulkStudioIds<TRes>
    implements CopyWith$Query$BulkStudioIds<TRes> {
  _CopyWithImpl$Query$BulkStudioIds(this._instance, this._then);

  final Query$BulkStudioIds _instance;

  final TRes Function(Query$BulkStudioIds) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findStudios = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$BulkStudioIds(
      findStudios: findStudios == _undefined || findStudios == null
          ? _instance.findStudios
          : (findStudios as Query$BulkStudioIds$findStudios),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$BulkStudioIds$findStudios<TRes> get findStudios {
    final local$findStudios = _instance.findStudios;
    return CopyWith$Query$BulkStudioIds$findStudios(
      local$findStudios,
      (e) => call(findStudios: e),
    );
  }
}

class _CopyWithStubImpl$Query$BulkStudioIds<TRes>
    implements CopyWith$Query$BulkStudioIds<TRes> {
  _CopyWithStubImpl$Query$BulkStudioIds(this._res);

  TRes _res;

  call({Query$BulkStudioIds$findStudios? findStudios, String? $__typename}) =>
      _res;

  CopyWith$Query$BulkStudioIds$findStudios<TRes> get findStudios =>
      CopyWith$Query$BulkStudioIds$findStudios.stub(_res);
}

const documentNodeQueryBulkStudioIds = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'BulkStudioIds'),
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
                  name: NameNode(value: 'count'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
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
Query$BulkStudioIds _parserFn$Query$BulkStudioIds(Map<String, dynamic> data) =>
    Query$BulkStudioIds.fromJson(data);
typedef OnQueryComplete$Query$BulkStudioIds = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$BulkStudioIds?,
);

class Options$Query$BulkStudioIds
    extends graphql.QueryOptions<Query$BulkStudioIds> {
  Options$Query$BulkStudioIds({
    String? operationName,
    Variables$Query$BulkStudioIds? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$BulkStudioIds? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$BulkStudioIds? onComplete,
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
                 data == null ? null : _parserFn$Query$BulkStudioIds(data),
               ),
         onError: onError,
         document: documentNodeQueryBulkStudioIds,
         parserFn: _parserFn$Query$BulkStudioIds,
       );

  final OnQueryComplete$Query$BulkStudioIds? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$BulkStudioIds
    extends graphql.WatchQueryOptions<Query$BulkStudioIds> {
  WatchOptions$Query$BulkStudioIds({
    String? operationName,
    Variables$Query$BulkStudioIds? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$BulkStudioIds? typedOptimisticResult,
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
         document: documentNodeQueryBulkStudioIds,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$BulkStudioIds,
       );
}

class FetchMoreOptions$Query$BulkStudioIds extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$BulkStudioIds({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$BulkStudioIds? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryBulkStudioIds,
       );
}

extension ClientExtension$Query$BulkStudioIds on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$BulkStudioIds>> query$BulkStudioIds([
    Options$Query$BulkStudioIds? options,
  ]) async => await this.query(options ?? Options$Query$BulkStudioIds());

  graphql.ObservableQuery<Query$BulkStudioIds> watchQuery$BulkStudioIds([
    WatchOptions$Query$BulkStudioIds? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$BulkStudioIds());

  void writeQuery$BulkStudioIds({
    required Query$BulkStudioIds data,
    Variables$Query$BulkStudioIds? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryBulkStudioIds),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$BulkStudioIds? readQuery$BulkStudioIds({
    Variables$Query$BulkStudioIds? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryBulkStudioIds),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$BulkStudioIds.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$BulkStudioIds> useQuery$BulkStudioIds([
  Options$Query$BulkStudioIds? options,
]) => graphql_flutter.useQuery(options ?? Options$Query$BulkStudioIds());
graphql.ObservableQuery<Query$BulkStudioIds> useWatchQuery$BulkStudioIds([
  WatchOptions$Query$BulkStudioIds? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$BulkStudioIds(),
);

class Query$BulkStudioIds$Widget
    extends graphql_flutter.Query<Query$BulkStudioIds> {
  Query$BulkStudioIds$Widget({
    widgets.Key? key,
    Options$Query$BulkStudioIds? options,
    required graphql_flutter.QueryBuilder<Query$BulkStudioIds> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$BulkStudioIds(),
         builder: builder,
       );
}

class Query$BulkStudioIds$findStudios {
  Query$BulkStudioIds$findStudios({
    required this.count,
    required this.studios,
    this.$__typename = 'FindStudiosResultType',
  });

  factory Query$BulkStudioIds$findStudios.fromJson(Map<String, dynamic> json) {
    final l$count = json['count'];
    final l$studios = json['studios'];
    final l$$__typename = json['__typename'];
    return Query$BulkStudioIds$findStudios(
      count: (l$count as int),
      studios: (l$studios as List<dynamic>)
          .map(
            (e) => Query$BulkStudioIds$findStudios$studios.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final int count;

  final List<Query$BulkStudioIds$findStudios$studios> studios;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$count = count;
    _resultData['count'] = l$count;
    final l$studios = studios;
    _resultData['studios'] = l$studios.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$count = count;
    final l$studios = studios;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$count,
      Object.hashAll(l$studios.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$BulkStudioIds$findStudios ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$count = count;
    final lOther$count = other.count;
    if (l$count != lOther$count) {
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

extension UtilityExtension$Query$BulkStudioIds$findStudios
    on Query$BulkStudioIds$findStudios {
  CopyWith$Query$BulkStudioIds$findStudios<Query$BulkStudioIds$findStudios>
  get copyWith => CopyWith$Query$BulkStudioIds$findStudios(this, (i) => i);
}

abstract class CopyWith$Query$BulkStudioIds$findStudios<TRes> {
  factory CopyWith$Query$BulkStudioIds$findStudios(
    Query$BulkStudioIds$findStudios instance,
    TRes Function(Query$BulkStudioIds$findStudios) then,
  ) = _CopyWithImpl$Query$BulkStudioIds$findStudios;

  factory CopyWith$Query$BulkStudioIds$findStudios.stub(TRes res) =
      _CopyWithStubImpl$Query$BulkStudioIds$findStudios;

  TRes call({
    int? count,
    List<Query$BulkStudioIds$findStudios$studios>? studios,
    String? $__typename,
  });
  TRes studios(
    Iterable<Query$BulkStudioIds$findStudios$studios> Function(
      Iterable<
        CopyWith$Query$BulkStudioIds$findStudios$studios<
          Query$BulkStudioIds$findStudios$studios
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$BulkStudioIds$findStudios<TRes>
    implements CopyWith$Query$BulkStudioIds$findStudios<TRes> {
  _CopyWithImpl$Query$BulkStudioIds$findStudios(this._instance, this._then);

  final Query$BulkStudioIds$findStudios _instance;

  final TRes Function(Query$BulkStudioIds$findStudios) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? count = _undefined,
    Object? studios = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$BulkStudioIds$findStudios(
      count: count == _undefined || count == null
          ? _instance.count
          : (count as int),
      studios: studios == _undefined || studios == null
          ? _instance.studios
          : (studios as List<Query$BulkStudioIds$findStudios$studios>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes studios(
    Iterable<Query$BulkStudioIds$findStudios$studios> Function(
      Iterable<
        CopyWith$Query$BulkStudioIds$findStudios$studios<
          Query$BulkStudioIds$findStudios$studios
        >
      >,
    )
    _fn,
  ) => call(
    studios: _fn(
      _instance.studios.map(
        (e) => CopyWith$Query$BulkStudioIds$findStudios$studios(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$BulkStudioIds$findStudios<TRes>
    implements CopyWith$Query$BulkStudioIds$findStudios<TRes> {
  _CopyWithStubImpl$Query$BulkStudioIds$findStudios(this._res);

  TRes _res;

  call({
    int? count,
    List<Query$BulkStudioIds$findStudios$studios>? studios,
    String? $__typename,
  }) => _res;

  studios(_fn) => _res;
}

class Query$BulkStudioIds$findStudios$studios {
  Query$BulkStudioIds$findStudios$studios({
    required this.id,
    this.$__typename = 'Studio',
  });

  factory Query$BulkStudioIds$findStudios$studios.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Query$BulkStudioIds$findStudios$studios(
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
    if (other is! Query$BulkStudioIds$findStudios$studios ||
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

extension UtilityExtension$Query$BulkStudioIds$findStudios$studios
    on Query$BulkStudioIds$findStudios$studios {
  CopyWith$Query$BulkStudioIds$findStudios$studios<
    Query$BulkStudioIds$findStudios$studios
  >
  get copyWith =>
      CopyWith$Query$BulkStudioIds$findStudios$studios(this, (i) => i);
}

abstract class CopyWith$Query$BulkStudioIds$findStudios$studios<TRes> {
  factory CopyWith$Query$BulkStudioIds$findStudios$studios(
    Query$BulkStudioIds$findStudios$studios instance,
    TRes Function(Query$BulkStudioIds$findStudios$studios) then,
  ) = _CopyWithImpl$Query$BulkStudioIds$findStudios$studios;

  factory CopyWith$Query$BulkStudioIds$findStudios$studios.stub(TRes res) =
      _CopyWithStubImpl$Query$BulkStudioIds$findStudios$studios;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Query$BulkStudioIds$findStudios$studios<TRes>
    implements CopyWith$Query$BulkStudioIds$findStudios$studios<TRes> {
  _CopyWithImpl$Query$BulkStudioIds$findStudios$studios(
    this._instance,
    this._then,
  );

  final Query$BulkStudioIds$findStudios$studios _instance;

  final TRes Function(Query$BulkStudioIds$findStudios$studios) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$BulkStudioIds$findStudios$studios(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Query$BulkStudioIds$findStudios$studios<TRes>
    implements CopyWith$Query$BulkStudioIds$findStudios$studios<TRes> {
  _CopyWithStubImpl$Query$BulkStudioIds$findStudios$studios(this._res);

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}

class Variables$Query$BulkTagIds {
  factory Variables$Query$BulkTagIds({
    Input$FindFilterType? filter,
    Input$TagFilterType? tag_filter,
  }) => Variables$Query$BulkTagIds._({
    if (filter != null) r'filter': filter,
    if (tag_filter != null) r'tag_filter': tag_filter,
  });

  Variables$Query$BulkTagIds._(this._$data);

  factory Variables$Query$BulkTagIds.fromJson(Map<String, dynamic> data) {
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
    return Variables$Query$BulkTagIds._(result$data);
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

  CopyWith$Variables$Query$BulkTagIds<Variables$Query$BulkTagIds>
  get copyWith => CopyWith$Variables$Query$BulkTagIds(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$BulkTagIds ||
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

abstract class CopyWith$Variables$Query$BulkTagIds<TRes> {
  factory CopyWith$Variables$Query$BulkTagIds(
    Variables$Query$BulkTagIds instance,
    TRes Function(Variables$Query$BulkTagIds) then,
  ) = _CopyWithImpl$Variables$Query$BulkTagIds;

  factory CopyWith$Variables$Query$BulkTagIds.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$BulkTagIds;

  TRes call({Input$FindFilterType? filter, Input$TagFilterType? tag_filter});
}

class _CopyWithImpl$Variables$Query$BulkTagIds<TRes>
    implements CopyWith$Variables$Query$BulkTagIds<TRes> {
  _CopyWithImpl$Variables$Query$BulkTagIds(this._instance, this._then);

  final Variables$Query$BulkTagIds _instance;

  final TRes Function(Variables$Query$BulkTagIds) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? filter = _undefined, Object? tag_filter = _undefined}) =>
      _then(
        Variables$Query$BulkTagIds._({
          ..._instance._$data,
          if (filter != _undefined) 'filter': (filter as Input$FindFilterType?),
          if (tag_filter != _undefined)
            'tag_filter': (tag_filter as Input$TagFilterType?),
        }),
      );
}

class _CopyWithStubImpl$Variables$Query$BulkTagIds<TRes>
    implements CopyWith$Variables$Query$BulkTagIds<TRes> {
  _CopyWithStubImpl$Variables$Query$BulkTagIds(this._res);

  TRes _res;

  call({Input$FindFilterType? filter, Input$TagFilterType? tag_filter}) => _res;
}

class Query$BulkTagIds {
  Query$BulkTagIds({required this.findTags, this.$__typename = 'Query'});

  factory Query$BulkTagIds.fromJson(Map<String, dynamic> json) {
    final l$findTags = json['findTags'];
    final l$$__typename = json['__typename'];
    return Query$BulkTagIds(
      findTags: Query$BulkTagIds$findTags.fromJson(
        (l$findTags as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$BulkTagIds$findTags findTags;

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
    if (other is! Query$BulkTagIds || runtimeType != other.runtimeType) {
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

extension UtilityExtension$Query$BulkTagIds on Query$BulkTagIds {
  CopyWith$Query$BulkTagIds<Query$BulkTagIds> get copyWith =>
      CopyWith$Query$BulkTagIds(this, (i) => i);
}

abstract class CopyWith$Query$BulkTagIds<TRes> {
  factory CopyWith$Query$BulkTagIds(
    Query$BulkTagIds instance,
    TRes Function(Query$BulkTagIds) then,
  ) = _CopyWithImpl$Query$BulkTagIds;

  factory CopyWith$Query$BulkTagIds.stub(TRes res) =
      _CopyWithStubImpl$Query$BulkTagIds;

  TRes call({Query$BulkTagIds$findTags? findTags, String? $__typename});
  CopyWith$Query$BulkTagIds$findTags<TRes> get findTags;
}

class _CopyWithImpl$Query$BulkTagIds<TRes>
    implements CopyWith$Query$BulkTagIds<TRes> {
  _CopyWithImpl$Query$BulkTagIds(this._instance, this._then);

  final Query$BulkTagIds _instance;

  final TRes Function(Query$BulkTagIds) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findTags = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$BulkTagIds(
      findTags: findTags == _undefined || findTags == null
          ? _instance.findTags
          : (findTags as Query$BulkTagIds$findTags),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$BulkTagIds$findTags<TRes> get findTags {
    final local$findTags = _instance.findTags;
    return CopyWith$Query$BulkTagIds$findTags(
      local$findTags,
      (e) => call(findTags: e),
    );
  }
}

class _CopyWithStubImpl$Query$BulkTagIds<TRes>
    implements CopyWith$Query$BulkTagIds<TRes> {
  _CopyWithStubImpl$Query$BulkTagIds(this._res);

  TRes _res;

  call({Query$BulkTagIds$findTags? findTags, String? $__typename}) => _res;

  CopyWith$Query$BulkTagIds$findTags<TRes> get findTags =>
      CopyWith$Query$BulkTagIds$findTags.stub(_res);
}

const documentNodeQueryBulkTagIds = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'BulkTagIds'),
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
                  name: NameNode(value: 'count'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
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
Query$BulkTagIds _parserFn$Query$BulkTagIds(Map<String, dynamic> data) =>
    Query$BulkTagIds.fromJson(data);
typedef OnQueryComplete$Query$BulkTagIds = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$BulkTagIds?,
);

class Options$Query$BulkTagIds extends graphql.QueryOptions<Query$BulkTagIds> {
  Options$Query$BulkTagIds({
    String? operationName,
    Variables$Query$BulkTagIds? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$BulkTagIds? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$BulkTagIds? onComplete,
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
                 data == null ? null : _parserFn$Query$BulkTagIds(data),
               ),
         onError: onError,
         document: documentNodeQueryBulkTagIds,
         parserFn: _parserFn$Query$BulkTagIds,
       );

  final OnQueryComplete$Query$BulkTagIds? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$BulkTagIds
    extends graphql.WatchQueryOptions<Query$BulkTagIds> {
  WatchOptions$Query$BulkTagIds({
    String? operationName,
    Variables$Query$BulkTagIds? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$BulkTagIds? typedOptimisticResult,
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
         document: documentNodeQueryBulkTagIds,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$BulkTagIds,
       );
}

class FetchMoreOptions$Query$BulkTagIds extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$BulkTagIds({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$BulkTagIds? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryBulkTagIds,
       );
}

extension ClientExtension$Query$BulkTagIds on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$BulkTagIds>> query$BulkTagIds([
    Options$Query$BulkTagIds? options,
  ]) async => await this.query(options ?? Options$Query$BulkTagIds());

  graphql.ObservableQuery<Query$BulkTagIds> watchQuery$BulkTagIds([
    WatchOptions$Query$BulkTagIds? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$BulkTagIds());

  void writeQuery$BulkTagIds({
    required Query$BulkTagIds data,
    Variables$Query$BulkTagIds? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryBulkTagIds),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$BulkTagIds? readQuery$BulkTagIds({
    Variables$Query$BulkTagIds? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryBulkTagIds),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$BulkTagIds.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$BulkTagIds> useQuery$BulkTagIds([
  Options$Query$BulkTagIds? options,
]) => graphql_flutter.useQuery(options ?? Options$Query$BulkTagIds());
graphql.ObservableQuery<Query$BulkTagIds> useWatchQuery$BulkTagIds([
  WatchOptions$Query$BulkTagIds? options,
]) => graphql_flutter.useWatchQuery(options ?? WatchOptions$Query$BulkTagIds());

class Query$BulkTagIds$Widget extends graphql_flutter.Query<Query$BulkTagIds> {
  Query$BulkTagIds$Widget({
    widgets.Key? key,
    Options$Query$BulkTagIds? options,
    required graphql_flutter.QueryBuilder<Query$BulkTagIds> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$BulkTagIds(),
         builder: builder,
       );
}

class Query$BulkTagIds$findTags {
  Query$BulkTagIds$findTags({
    required this.count,
    required this.tags,
    this.$__typename = 'FindTagsResultType',
  });

  factory Query$BulkTagIds$findTags.fromJson(Map<String, dynamic> json) {
    final l$count = json['count'];
    final l$tags = json['tags'];
    final l$$__typename = json['__typename'];
    return Query$BulkTagIds$findTags(
      count: (l$count as int),
      tags: (l$tags as List<dynamic>)
          .map(
            (e) => Query$BulkTagIds$findTags$tags.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final int count;

  final List<Query$BulkTagIds$findTags$tags> tags;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$count = count;
    _resultData['count'] = l$count;
    final l$tags = tags;
    _resultData['tags'] = l$tags.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$count = count;
    final l$tags = tags;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$count,
      Object.hashAll(l$tags.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$BulkTagIds$findTags ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$count = count;
    final lOther$count = other.count;
    if (l$count != lOther$count) {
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

extension UtilityExtension$Query$BulkTagIds$findTags
    on Query$BulkTagIds$findTags {
  CopyWith$Query$BulkTagIds$findTags<Query$BulkTagIds$findTags> get copyWith =>
      CopyWith$Query$BulkTagIds$findTags(this, (i) => i);
}

abstract class CopyWith$Query$BulkTagIds$findTags<TRes> {
  factory CopyWith$Query$BulkTagIds$findTags(
    Query$BulkTagIds$findTags instance,
    TRes Function(Query$BulkTagIds$findTags) then,
  ) = _CopyWithImpl$Query$BulkTagIds$findTags;

  factory CopyWith$Query$BulkTagIds$findTags.stub(TRes res) =
      _CopyWithStubImpl$Query$BulkTagIds$findTags;

  TRes call({
    int? count,
    List<Query$BulkTagIds$findTags$tags>? tags,
    String? $__typename,
  });
  TRes tags(
    Iterable<Query$BulkTagIds$findTags$tags> Function(
      Iterable<
        CopyWith$Query$BulkTagIds$findTags$tags<Query$BulkTagIds$findTags$tags>
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$BulkTagIds$findTags<TRes>
    implements CopyWith$Query$BulkTagIds$findTags<TRes> {
  _CopyWithImpl$Query$BulkTagIds$findTags(this._instance, this._then);

  final Query$BulkTagIds$findTags _instance;

  final TRes Function(Query$BulkTagIds$findTags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? count = _undefined,
    Object? tags = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$BulkTagIds$findTags(
      count: count == _undefined || count == null
          ? _instance.count
          : (count as int),
      tags: tags == _undefined || tags == null
          ? _instance.tags
          : (tags as List<Query$BulkTagIds$findTags$tags>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes tags(
    Iterable<Query$BulkTagIds$findTags$tags> Function(
      Iterable<
        CopyWith$Query$BulkTagIds$findTags$tags<Query$BulkTagIds$findTags$tags>
      >,
    )
    _fn,
  ) => call(
    tags: _fn(
      _instance.tags.map(
        (e) => CopyWith$Query$BulkTagIds$findTags$tags(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$BulkTagIds$findTags<TRes>
    implements CopyWith$Query$BulkTagIds$findTags<TRes> {
  _CopyWithStubImpl$Query$BulkTagIds$findTags(this._res);

  TRes _res;

  call({
    int? count,
    List<Query$BulkTagIds$findTags$tags>? tags,
    String? $__typename,
  }) => _res;

  tags(_fn) => _res;
}

class Query$BulkTagIds$findTags$tags {
  Query$BulkTagIds$findTags$tags({required this.id, this.$__typename = 'Tag'});

  factory Query$BulkTagIds$findTags$tags.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Query$BulkTagIds$findTags$tags(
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
    if (other is! Query$BulkTagIds$findTags$tags ||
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

extension UtilityExtension$Query$BulkTagIds$findTags$tags
    on Query$BulkTagIds$findTags$tags {
  CopyWith$Query$BulkTagIds$findTags$tags<Query$BulkTagIds$findTags$tags>
  get copyWith => CopyWith$Query$BulkTagIds$findTags$tags(this, (i) => i);
}

abstract class CopyWith$Query$BulkTagIds$findTags$tags<TRes> {
  factory CopyWith$Query$BulkTagIds$findTags$tags(
    Query$BulkTagIds$findTags$tags instance,
    TRes Function(Query$BulkTagIds$findTags$tags) then,
  ) = _CopyWithImpl$Query$BulkTagIds$findTags$tags;

  factory CopyWith$Query$BulkTagIds$findTags$tags.stub(TRes res) =
      _CopyWithStubImpl$Query$BulkTagIds$findTags$tags;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Query$BulkTagIds$findTags$tags<TRes>
    implements CopyWith$Query$BulkTagIds$findTags$tags<TRes> {
  _CopyWithImpl$Query$BulkTagIds$findTags$tags(this._instance, this._then);

  final Query$BulkTagIds$findTags$tags _instance;

  final TRes Function(Query$BulkTagIds$findTags$tags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$BulkTagIds$findTags$tags(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Query$BulkTagIds$findTags$tags<TRes>
    implements CopyWith$Query$BulkTagIds$findTags$tags<TRes> {
  _CopyWithStubImpl$Query$BulkTagIds$findTags$tags(this._res);

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}

class Variables$Query$BulkGroupIds {
  factory Variables$Query$BulkGroupIds({
    Input$FindFilterType? filter,
    Input$GroupFilterType? group_filter,
  }) => Variables$Query$BulkGroupIds._({
    if (filter != null) r'filter': filter,
    if (group_filter != null) r'group_filter': group_filter,
  });

  Variables$Query$BulkGroupIds._(this._$data);

  factory Variables$Query$BulkGroupIds.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('filter')) {
      final l$filter = data['filter'];
      result$data['filter'] = l$filter == null
          ? null
          : Input$FindFilterType.fromJson((l$filter as Map<String, dynamic>));
    }
    if (data.containsKey('group_filter')) {
      final l$group_filter = data['group_filter'];
      result$data['group_filter'] = l$group_filter == null
          ? null
          : Input$GroupFilterType.fromJson(
              (l$group_filter as Map<String, dynamic>),
            );
    }
    return Variables$Query$BulkGroupIds._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$FindFilterType? get filter =>
      (_$data['filter'] as Input$FindFilterType?);

  Input$GroupFilterType? get group_filter =>
      (_$data['group_filter'] as Input$GroupFilterType?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('filter')) {
      final l$filter = filter;
      result$data['filter'] = l$filter?.toJson();
    }
    if (_$data.containsKey('group_filter')) {
      final l$group_filter = group_filter;
      result$data['group_filter'] = l$group_filter?.toJson();
    }
    return result$data;
  }

  CopyWith$Variables$Query$BulkGroupIds<Variables$Query$BulkGroupIds>
  get copyWith => CopyWith$Variables$Query$BulkGroupIds(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$BulkGroupIds ||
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
    final l$group_filter = group_filter;
    final lOther$group_filter = other.group_filter;
    if (_$data.containsKey('group_filter') !=
        other._$data.containsKey('group_filter')) {
      return false;
    }
    if (l$group_filter != lOther$group_filter) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$filter = filter;
    final l$group_filter = group_filter;
    return Object.hashAll([
      _$data.containsKey('filter') ? l$filter : const {},
      _$data.containsKey('group_filter') ? l$group_filter : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$BulkGroupIds<TRes> {
  factory CopyWith$Variables$Query$BulkGroupIds(
    Variables$Query$BulkGroupIds instance,
    TRes Function(Variables$Query$BulkGroupIds) then,
  ) = _CopyWithImpl$Variables$Query$BulkGroupIds;

  factory CopyWith$Variables$Query$BulkGroupIds.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$BulkGroupIds;

  TRes call({
    Input$FindFilterType? filter,
    Input$GroupFilterType? group_filter,
  });
}

class _CopyWithImpl$Variables$Query$BulkGroupIds<TRes>
    implements CopyWith$Variables$Query$BulkGroupIds<TRes> {
  _CopyWithImpl$Variables$Query$BulkGroupIds(this._instance, this._then);

  final Variables$Query$BulkGroupIds _instance;

  final TRes Function(Variables$Query$BulkGroupIds) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? filter = _undefined, Object? group_filter = _undefined}) =>
      _then(
        Variables$Query$BulkGroupIds._({
          ..._instance._$data,
          if (filter != _undefined) 'filter': (filter as Input$FindFilterType?),
          if (group_filter != _undefined)
            'group_filter': (group_filter as Input$GroupFilterType?),
        }),
      );
}

class _CopyWithStubImpl$Variables$Query$BulkGroupIds<TRes>
    implements CopyWith$Variables$Query$BulkGroupIds<TRes> {
  _CopyWithStubImpl$Variables$Query$BulkGroupIds(this._res);

  TRes _res;

  call({Input$FindFilterType? filter, Input$GroupFilterType? group_filter}) =>
      _res;
}

class Query$BulkGroupIds {
  Query$BulkGroupIds({required this.findGroups, this.$__typename = 'Query'});

  factory Query$BulkGroupIds.fromJson(Map<String, dynamic> json) {
    final l$findGroups = json['findGroups'];
    final l$$__typename = json['__typename'];
    return Query$BulkGroupIds(
      findGroups: Query$BulkGroupIds$findGroups.fromJson(
        (l$findGroups as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$BulkGroupIds$findGroups findGroups;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findGroups = findGroups;
    _resultData['findGroups'] = l$findGroups.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findGroups = findGroups;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findGroups, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$BulkGroupIds || runtimeType != other.runtimeType) {
      return false;
    }
    final l$findGroups = findGroups;
    final lOther$findGroups = other.findGroups;
    if (l$findGroups != lOther$findGroups) {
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

extension UtilityExtension$Query$BulkGroupIds on Query$BulkGroupIds {
  CopyWith$Query$BulkGroupIds<Query$BulkGroupIds> get copyWith =>
      CopyWith$Query$BulkGroupIds(this, (i) => i);
}

abstract class CopyWith$Query$BulkGroupIds<TRes> {
  factory CopyWith$Query$BulkGroupIds(
    Query$BulkGroupIds instance,
    TRes Function(Query$BulkGroupIds) then,
  ) = _CopyWithImpl$Query$BulkGroupIds;

  factory CopyWith$Query$BulkGroupIds.stub(TRes res) =
      _CopyWithStubImpl$Query$BulkGroupIds;

  TRes call({Query$BulkGroupIds$findGroups? findGroups, String? $__typename});
  CopyWith$Query$BulkGroupIds$findGroups<TRes> get findGroups;
}

class _CopyWithImpl$Query$BulkGroupIds<TRes>
    implements CopyWith$Query$BulkGroupIds<TRes> {
  _CopyWithImpl$Query$BulkGroupIds(this._instance, this._then);

  final Query$BulkGroupIds _instance;

  final TRes Function(Query$BulkGroupIds) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findGroups = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$BulkGroupIds(
      findGroups: findGroups == _undefined || findGroups == null
          ? _instance.findGroups
          : (findGroups as Query$BulkGroupIds$findGroups),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$BulkGroupIds$findGroups<TRes> get findGroups {
    final local$findGroups = _instance.findGroups;
    return CopyWith$Query$BulkGroupIds$findGroups(
      local$findGroups,
      (e) => call(findGroups: e),
    );
  }
}

class _CopyWithStubImpl$Query$BulkGroupIds<TRes>
    implements CopyWith$Query$BulkGroupIds<TRes> {
  _CopyWithStubImpl$Query$BulkGroupIds(this._res);

  TRes _res;

  call({Query$BulkGroupIds$findGroups? findGroups, String? $__typename}) =>
      _res;

  CopyWith$Query$BulkGroupIds$findGroups<TRes> get findGroups =>
      CopyWith$Query$BulkGroupIds$findGroups.stub(_res);
}

const documentNodeQueryBulkGroupIds = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'BulkGroupIds'),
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
          variable: VariableNode(name: NameNode(value: 'group_filter')),
          type: NamedTypeNode(
            name: NameNode(value: 'GroupFilterType'),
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
            name: NameNode(value: 'findGroups'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: VariableNode(name: NameNode(value: 'filter')),
              ),
              ArgumentNode(
                name: NameNode(value: 'group_filter'),
                value: VariableNode(name: NameNode(value: 'group_filter')),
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
                  name: NameNode(value: 'groups'),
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
Query$BulkGroupIds _parserFn$Query$BulkGroupIds(Map<String, dynamic> data) =>
    Query$BulkGroupIds.fromJson(data);
typedef OnQueryComplete$Query$BulkGroupIds = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$BulkGroupIds?,
);

class Options$Query$BulkGroupIds
    extends graphql.QueryOptions<Query$BulkGroupIds> {
  Options$Query$BulkGroupIds({
    String? operationName,
    Variables$Query$BulkGroupIds? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$BulkGroupIds? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$BulkGroupIds? onComplete,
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
                 data == null ? null : _parserFn$Query$BulkGroupIds(data),
               ),
         onError: onError,
         document: documentNodeQueryBulkGroupIds,
         parserFn: _parserFn$Query$BulkGroupIds,
       );

  final OnQueryComplete$Query$BulkGroupIds? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$BulkGroupIds
    extends graphql.WatchQueryOptions<Query$BulkGroupIds> {
  WatchOptions$Query$BulkGroupIds({
    String? operationName,
    Variables$Query$BulkGroupIds? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$BulkGroupIds? typedOptimisticResult,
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
         document: documentNodeQueryBulkGroupIds,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$BulkGroupIds,
       );
}

class FetchMoreOptions$Query$BulkGroupIds extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$BulkGroupIds({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$BulkGroupIds? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryBulkGroupIds,
       );
}

extension ClientExtension$Query$BulkGroupIds on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$BulkGroupIds>> query$BulkGroupIds([
    Options$Query$BulkGroupIds? options,
  ]) async => await this.query(options ?? Options$Query$BulkGroupIds());

  graphql.ObservableQuery<Query$BulkGroupIds> watchQuery$BulkGroupIds([
    WatchOptions$Query$BulkGroupIds? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$BulkGroupIds());

  void writeQuery$BulkGroupIds({
    required Query$BulkGroupIds data,
    Variables$Query$BulkGroupIds? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryBulkGroupIds),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$BulkGroupIds? readQuery$BulkGroupIds({
    Variables$Query$BulkGroupIds? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryBulkGroupIds),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$BulkGroupIds.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$BulkGroupIds> useQuery$BulkGroupIds([
  Options$Query$BulkGroupIds? options,
]) => graphql_flutter.useQuery(options ?? Options$Query$BulkGroupIds());
graphql.ObservableQuery<Query$BulkGroupIds> useWatchQuery$BulkGroupIds([
  WatchOptions$Query$BulkGroupIds? options,
]) =>
    graphql_flutter.useWatchQuery(options ?? WatchOptions$Query$BulkGroupIds());

class Query$BulkGroupIds$Widget
    extends graphql_flutter.Query<Query$BulkGroupIds> {
  Query$BulkGroupIds$Widget({
    widgets.Key? key,
    Options$Query$BulkGroupIds? options,
    required graphql_flutter.QueryBuilder<Query$BulkGroupIds> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$BulkGroupIds(),
         builder: builder,
       );
}

class Query$BulkGroupIds$findGroups {
  Query$BulkGroupIds$findGroups({
    required this.count,
    required this.groups,
    this.$__typename = 'FindGroupsResultType',
  });

  factory Query$BulkGroupIds$findGroups.fromJson(Map<String, dynamic> json) {
    final l$count = json['count'];
    final l$groups = json['groups'];
    final l$$__typename = json['__typename'];
    return Query$BulkGroupIds$findGroups(
      count: (l$count as int),
      groups: (l$groups as List<dynamic>)
          .map(
            (e) => Query$BulkGroupIds$findGroups$groups.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final int count;

  final List<Query$BulkGroupIds$findGroups$groups> groups;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$count = count;
    _resultData['count'] = l$count;
    final l$groups = groups;
    _resultData['groups'] = l$groups.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$count = count;
    final l$groups = groups;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$count,
      Object.hashAll(l$groups.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$BulkGroupIds$findGroups ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$count = count;
    final lOther$count = other.count;
    if (l$count != lOther$count) {
      return false;
    }
    final l$groups = groups;
    final lOther$groups = other.groups;
    if (l$groups.length != lOther$groups.length) {
      return false;
    }
    for (int i = 0; i < l$groups.length; i++) {
      final l$groups$entry = l$groups[i];
      final lOther$groups$entry = lOther$groups[i];
      if (l$groups$entry != lOther$groups$entry) {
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

extension UtilityExtension$Query$BulkGroupIds$findGroups
    on Query$BulkGroupIds$findGroups {
  CopyWith$Query$BulkGroupIds$findGroups<Query$BulkGroupIds$findGroups>
  get copyWith => CopyWith$Query$BulkGroupIds$findGroups(this, (i) => i);
}

abstract class CopyWith$Query$BulkGroupIds$findGroups<TRes> {
  factory CopyWith$Query$BulkGroupIds$findGroups(
    Query$BulkGroupIds$findGroups instance,
    TRes Function(Query$BulkGroupIds$findGroups) then,
  ) = _CopyWithImpl$Query$BulkGroupIds$findGroups;

  factory CopyWith$Query$BulkGroupIds$findGroups.stub(TRes res) =
      _CopyWithStubImpl$Query$BulkGroupIds$findGroups;

  TRes call({
    int? count,
    List<Query$BulkGroupIds$findGroups$groups>? groups,
    String? $__typename,
  });
  TRes groups(
    Iterable<Query$BulkGroupIds$findGroups$groups> Function(
      Iterable<
        CopyWith$Query$BulkGroupIds$findGroups$groups<
          Query$BulkGroupIds$findGroups$groups
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$BulkGroupIds$findGroups<TRes>
    implements CopyWith$Query$BulkGroupIds$findGroups<TRes> {
  _CopyWithImpl$Query$BulkGroupIds$findGroups(this._instance, this._then);

  final Query$BulkGroupIds$findGroups _instance;

  final TRes Function(Query$BulkGroupIds$findGroups) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? count = _undefined,
    Object? groups = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$BulkGroupIds$findGroups(
      count: count == _undefined || count == null
          ? _instance.count
          : (count as int),
      groups: groups == _undefined || groups == null
          ? _instance.groups
          : (groups as List<Query$BulkGroupIds$findGroups$groups>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes groups(
    Iterable<Query$BulkGroupIds$findGroups$groups> Function(
      Iterable<
        CopyWith$Query$BulkGroupIds$findGroups$groups<
          Query$BulkGroupIds$findGroups$groups
        >
      >,
    )
    _fn,
  ) => call(
    groups: _fn(
      _instance.groups.map(
        (e) => CopyWith$Query$BulkGroupIds$findGroups$groups(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$BulkGroupIds$findGroups<TRes>
    implements CopyWith$Query$BulkGroupIds$findGroups<TRes> {
  _CopyWithStubImpl$Query$BulkGroupIds$findGroups(this._res);

  TRes _res;

  call({
    int? count,
    List<Query$BulkGroupIds$findGroups$groups>? groups,
    String? $__typename,
  }) => _res;

  groups(_fn) => _res;
}

class Query$BulkGroupIds$findGroups$groups {
  Query$BulkGroupIds$findGroups$groups({
    required this.id,
    this.$__typename = 'Group',
  });

  factory Query$BulkGroupIds$findGroups$groups.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Query$BulkGroupIds$findGroups$groups(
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
    if (other is! Query$BulkGroupIds$findGroups$groups ||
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

extension UtilityExtension$Query$BulkGroupIds$findGroups$groups
    on Query$BulkGroupIds$findGroups$groups {
  CopyWith$Query$BulkGroupIds$findGroups$groups<
    Query$BulkGroupIds$findGroups$groups
  >
  get copyWith => CopyWith$Query$BulkGroupIds$findGroups$groups(this, (i) => i);
}

abstract class CopyWith$Query$BulkGroupIds$findGroups$groups<TRes> {
  factory CopyWith$Query$BulkGroupIds$findGroups$groups(
    Query$BulkGroupIds$findGroups$groups instance,
    TRes Function(Query$BulkGroupIds$findGroups$groups) then,
  ) = _CopyWithImpl$Query$BulkGroupIds$findGroups$groups;

  factory CopyWith$Query$BulkGroupIds$findGroups$groups.stub(TRes res) =
      _CopyWithStubImpl$Query$BulkGroupIds$findGroups$groups;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Query$BulkGroupIds$findGroups$groups<TRes>
    implements CopyWith$Query$BulkGroupIds$findGroups$groups<TRes> {
  _CopyWithImpl$Query$BulkGroupIds$findGroups$groups(
    this._instance,
    this._then,
  );

  final Query$BulkGroupIds$findGroups$groups _instance;

  final TRes Function(Query$BulkGroupIds$findGroups$groups) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$BulkGroupIds$findGroups$groups(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Query$BulkGroupIds$findGroups$groups<TRes>
    implements CopyWith$Query$BulkGroupIds$findGroups$groups<TRes> {
  _CopyWithStubImpl$Query$BulkGroupIds$findGroups$groups(this._res);

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}

class Variables$Query$BulkMarkerIds {
  factory Variables$Query$BulkMarkerIds({
    Input$FindFilterType? filter,
    Input$SceneMarkerFilterType? scene_marker_filter,
  }) => Variables$Query$BulkMarkerIds._({
    if (filter != null) r'filter': filter,
    if (scene_marker_filter != null)
      r'scene_marker_filter': scene_marker_filter,
  });

  Variables$Query$BulkMarkerIds._(this._$data);

  factory Variables$Query$BulkMarkerIds.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('filter')) {
      final l$filter = data['filter'];
      result$data['filter'] = l$filter == null
          ? null
          : Input$FindFilterType.fromJson((l$filter as Map<String, dynamic>));
    }
    if (data.containsKey('scene_marker_filter')) {
      final l$scene_marker_filter = data['scene_marker_filter'];
      result$data['scene_marker_filter'] = l$scene_marker_filter == null
          ? null
          : Input$SceneMarkerFilterType.fromJson(
              (l$scene_marker_filter as Map<String, dynamic>),
            );
    }
    return Variables$Query$BulkMarkerIds._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$FindFilterType? get filter =>
      (_$data['filter'] as Input$FindFilterType?);

  Input$SceneMarkerFilterType? get scene_marker_filter =>
      (_$data['scene_marker_filter'] as Input$SceneMarkerFilterType?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('filter')) {
      final l$filter = filter;
      result$data['filter'] = l$filter?.toJson();
    }
    if (_$data.containsKey('scene_marker_filter')) {
      final l$scene_marker_filter = scene_marker_filter;
      result$data['scene_marker_filter'] = l$scene_marker_filter?.toJson();
    }
    return result$data;
  }

  CopyWith$Variables$Query$BulkMarkerIds<Variables$Query$BulkMarkerIds>
  get copyWith => CopyWith$Variables$Query$BulkMarkerIds(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$BulkMarkerIds ||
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
    final l$scene_marker_filter = scene_marker_filter;
    final lOther$scene_marker_filter = other.scene_marker_filter;
    if (_$data.containsKey('scene_marker_filter') !=
        other._$data.containsKey('scene_marker_filter')) {
      return false;
    }
    if (l$scene_marker_filter != lOther$scene_marker_filter) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$filter = filter;
    final l$scene_marker_filter = scene_marker_filter;
    return Object.hashAll([
      _$data.containsKey('filter') ? l$filter : const {},
      _$data.containsKey('scene_marker_filter')
          ? l$scene_marker_filter
          : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$BulkMarkerIds<TRes> {
  factory CopyWith$Variables$Query$BulkMarkerIds(
    Variables$Query$BulkMarkerIds instance,
    TRes Function(Variables$Query$BulkMarkerIds) then,
  ) = _CopyWithImpl$Variables$Query$BulkMarkerIds;

  factory CopyWith$Variables$Query$BulkMarkerIds.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$BulkMarkerIds;

  TRes call({
    Input$FindFilterType? filter,
    Input$SceneMarkerFilterType? scene_marker_filter,
  });
}

class _CopyWithImpl$Variables$Query$BulkMarkerIds<TRes>
    implements CopyWith$Variables$Query$BulkMarkerIds<TRes> {
  _CopyWithImpl$Variables$Query$BulkMarkerIds(this._instance, this._then);

  final Variables$Query$BulkMarkerIds _instance;

  final TRes Function(Variables$Query$BulkMarkerIds) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? filter = _undefined,
    Object? scene_marker_filter = _undefined,
  }) => _then(
    Variables$Query$BulkMarkerIds._({
      ..._instance._$data,
      if (filter != _undefined) 'filter': (filter as Input$FindFilterType?),
      if (scene_marker_filter != _undefined)
        'scene_marker_filter':
            (scene_marker_filter as Input$SceneMarkerFilterType?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$BulkMarkerIds<TRes>
    implements CopyWith$Variables$Query$BulkMarkerIds<TRes> {
  _CopyWithStubImpl$Variables$Query$BulkMarkerIds(this._res);

  TRes _res;

  call({
    Input$FindFilterType? filter,
    Input$SceneMarkerFilterType? scene_marker_filter,
  }) => _res;
}

class Query$BulkMarkerIds {
  Query$BulkMarkerIds({
    required this.findSceneMarkers,
    this.$__typename = 'Query',
  });

  factory Query$BulkMarkerIds.fromJson(Map<String, dynamic> json) {
    final l$findSceneMarkers = json['findSceneMarkers'];
    final l$$__typename = json['__typename'];
    return Query$BulkMarkerIds(
      findSceneMarkers: Query$BulkMarkerIds$findSceneMarkers.fromJson(
        (l$findSceneMarkers as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$BulkMarkerIds$findSceneMarkers findSceneMarkers;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findSceneMarkers = findSceneMarkers;
    _resultData['findSceneMarkers'] = l$findSceneMarkers.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findSceneMarkers = findSceneMarkers;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findSceneMarkers, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$BulkMarkerIds || runtimeType != other.runtimeType) {
      return false;
    }
    final l$findSceneMarkers = findSceneMarkers;
    final lOther$findSceneMarkers = other.findSceneMarkers;
    if (l$findSceneMarkers != lOther$findSceneMarkers) {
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

extension UtilityExtension$Query$BulkMarkerIds on Query$BulkMarkerIds {
  CopyWith$Query$BulkMarkerIds<Query$BulkMarkerIds> get copyWith =>
      CopyWith$Query$BulkMarkerIds(this, (i) => i);
}

abstract class CopyWith$Query$BulkMarkerIds<TRes> {
  factory CopyWith$Query$BulkMarkerIds(
    Query$BulkMarkerIds instance,
    TRes Function(Query$BulkMarkerIds) then,
  ) = _CopyWithImpl$Query$BulkMarkerIds;

  factory CopyWith$Query$BulkMarkerIds.stub(TRes res) =
      _CopyWithStubImpl$Query$BulkMarkerIds;

  TRes call({
    Query$BulkMarkerIds$findSceneMarkers? findSceneMarkers,
    String? $__typename,
  });
  CopyWith$Query$BulkMarkerIds$findSceneMarkers<TRes> get findSceneMarkers;
}

class _CopyWithImpl$Query$BulkMarkerIds<TRes>
    implements CopyWith$Query$BulkMarkerIds<TRes> {
  _CopyWithImpl$Query$BulkMarkerIds(this._instance, this._then);

  final Query$BulkMarkerIds _instance;

  final TRes Function(Query$BulkMarkerIds) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findSceneMarkers = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$BulkMarkerIds(
      findSceneMarkers:
          findSceneMarkers == _undefined || findSceneMarkers == null
          ? _instance.findSceneMarkers
          : (findSceneMarkers as Query$BulkMarkerIds$findSceneMarkers),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$BulkMarkerIds$findSceneMarkers<TRes> get findSceneMarkers {
    final local$findSceneMarkers = _instance.findSceneMarkers;
    return CopyWith$Query$BulkMarkerIds$findSceneMarkers(
      local$findSceneMarkers,
      (e) => call(findSceneMarkers: e),
    );
  }
}

class _CopyWithStubImpl$Query$BulkMarkerIds<TRes>
    implements CopyWith$Query$BulkMarkerIds<TRes> {
  _CopyWithStubImpl$Query$BulkMarkerIds(this._res);

  TRes _res;

  call({
    Query$BulkMarkerIds$findSceneMarkers? findSceneMarkers,
    String? $__typename,
  }) => _res;

  CopyWith$Query$BulkMarkerIds$findSceneMarkers<TRes> get findSceneMarkers =>
      CopyWith$Query$BulkMarkerIds$findSceneMarkers.stub(_res);
}

const documentNodeQueryBulkMarkerIds = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'BulkMarkerIds'),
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
          variable: VariableNode(name: NameNode(value: 'scene_marker_filter')),
          type: NamedTypeNode(
            name: NameNode(value: 'SceneMarkerFilterType'),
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
            name: NameNode(value: 'findSceneMarkers'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: VariableNode(name: NameNode(value: 'filter')),
              ),
              ArgumentNode(
                name: NameNode(value: 'scene_marker_filter'),
                value: VariableNode(
                  name: NameNode(value: 'scene_marker_filter'),
                ),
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
Query$BulkMarkerIds _parserFn$Query$BulkMarkerIds(Map<String, dynamic> data) =>
    Query$BulkMarkerIds.fromJson(data);
typedef OnQueryComplete$Query$BulkMarkerIds = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$BulkMarkerIds?,
);

class Options$Query$BulkMarkerIds
    extends graphql.QueryOptions<Query$BulkMarkerIds> {
  Options$Query$BulkMarkerIds({
    String? operationName,
    Variables$Query$BulkMarkerIds? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$BulkMarkerIds? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$BulkMarkerIds? onComplete,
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
                 data == null ? null : _parserFn$Query$BulkMarkerIds(data),
               ),
         onError: onError,
         document: documentNodeQueryBulkMarkerIds,
         parserFn: _parserFn$Query$BulkMarkerIds,
       );

  final OnQueryComplete$Query$BulkMarkerIds? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$BulkMarkerIds
    extends graphql.WatchQueryOptions<Query$BulkMarkerIds> {
  WatchOptions$Query$BulkMarkerIds({
    String? operationName,
    Variables$Query$BulkMarkerIds? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$BulkMarkerIds? typedOptimisticResult,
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
         document: documentNodeQueryBulkMarkerIds,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$BulkMarkerIds,
       );
}

class FetchMoreOptions$Query$BulkMarkerIds extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$BulkMarkerIds({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$BulkMarkerIds? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryBulkMarkerIds,
       );
}

extension ClientExtension$Query$BulkMarkerIds on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$BulkMarkerIds>> query$BulkMarkerIds([
    Options$Query$BulkMarkerIds? options,
  ]) async => await this.query(options ?? Options$Query$BulkMarkerIds());

  graphql.ObservableQuery<Query$BulkMarkerIds> watchQuery$BulkMarkerIds([
    WatchOptions$Query$BulkMarkerIds? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$BulkMarkerIds());

  void writeQuery$BulkMarkerIds({
    required Query$BulkMarkerIds data,
    Variables$Query$BulkMarkerIds? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryBulkMarkerIds),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$BulkMarkerIds? readQuery$BulkMarkerIds({
    Variables$Query$BulkMarkerIds? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryBulkMarkerIds),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$BulkMarkerIds.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$BulkMarkerIds> useQuery$BulkMarkerIds([
  Options$Query$BulkMarkerIds? options,
]) => graphql_flutter.useQuery(options ?? Options$Query$BulkMarkerIds());
graphql.ObservableQuery<Query$BulkMarkerIds> useWatchQuery$BulkMarkerIds([
  WatchOptions$Query$BulkMarkerIds? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$BulkMarkerIds(),
);

class Query$BulkMarkerIds$Widget
    extends graphql_flutter.Query<Query$BulkMarkerIds> {
  Query$BulkMarkerIds$Widget({
    widgets.Key? key,
    Options$Query$BulkMarkerIds? options,
    required graphql_flutter.QueryBuilder<Query$BulkMarkerIds> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$BulkMarkerIds(),
         builder: builder,
       );
}

class Query$BulkMarkerIds$findSceneMarkers {
  Query$BulkMarkerIds$findSceneMarkers({
    required this.count,
    required this.scene_markers,
    this.$__typename = 'FindSceneMarkersResultType',
  });

  factory Query$BulkMarkerIds$findSceneMarkers.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$count = json['count'];
    final l$scene_markers = json['scene_markers'];
    final l$$__typename = json['__typename'];
    return Query$BulkMarkerIds$findSceneMarkers(
      count: (l$count as int),
      scene_markers: (l$scene_markers as List<dynamic>)
          .map(
            (e) => Query$BulkMarkerIds$findSceneMarkers$scene_markers.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final int count;

  final List<Query$BulkMarkerIds$findSceneMarkers$scene_markers> scene_markers;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$count = count;
    _resultData['count'] = l$count;
    final l$scene_markers = scene_markers;
    _resultData['scene_markers'] = l$scene_markers
        .map((e) => e.toJson())
        .toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$count = count;
    final l$scene_markers = scene_markers;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$count,
      Object.hashAll(l$scene_markers.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$BulkMarkerIds$findSceneMarkers ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$count = count;
    final lOther$count = other.count;
    if (l$count != lOther$count) {
      return false;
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
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$BulkMarkerIds$findSceneMarkers
    on Query$BulkMarkerIds$findSceneMarkers {
  CopyWith$Query$BulkMarkerIds$findSceneMarkers<
    Query$BulkMarkerIds$findSceneMarkers
  >
  get copyWith => CopyWith$Query$BulkMarkerIds$findSceneMarkers(this, (i) => i);
}

abstract class CopyWith$Query$BulkMarkerIds$findSceneMarkers<TRes> {
  factory CopyWith$Query$BulkMarkerIds$findSceneMarkers(
    Query$BulkMarkerIds$findSceneMarkers instance,
    TRes Function(Query$BulkMarkerIds$findSceneMarkers) then,
  ) = _CopyWithImpl$Query$BulkMarkerIds$findSceneMarkers;

  factory CopyWith$Query$BulkMarkerIds$findSceneMarkers.stub(TRes res) =
      _CopyWithStubImpl$Query$BulkMarkerIds$findSceneMarkers;

  TRes call({
    int? count,
    List<Query$BulkMarkerIds$findSceneMarkers$scene_markers>? scene_markers,
    String? $__typename,
  });
  TRes scene_markers(
    Iterable<Query$BulkMarkerIds$findSceneMarkers$scene_markers> Function(
      Iterable<
        CopyWith$Query$BulkMarkerIds$findSceneMarkers$scene_markers<
          Query$BulkMarkerIds$findSceneMarkers$scene_markers
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$BulkMarkerIds$findSceneMarkers<TRes>
    implements CopyWith$Query$BulkMarkerIds$findSceneMarkers<TRes> {
  _CopyWithImpl$Query$BulkMarkerIds$findSceneMarkers(
    this._instance,
    this._then,
  );

  final Query$BulkMarkerIds$findSceneMarkers _instance;

  final TRes Function(Query$BulkMarkerIds$findSceneMarkers) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? count = _undefined,
    Object? scene_markers = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$BulkMarkerIds$findSceneMarkers(
      count: count == _undefined || count == null
          ? _instance.count
          : (count as int),
      scene_markers: scene_markers == _undefined || scene_markers == null
          ? _instance.scene_markers
          : (scene_markers
                as List<Query$BulkMarkerIds$findSceneMarkers$scene_markers>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes scene_markers(
    Iterable<Query$BulkMarkerIds$findSceneMarkers$scene_markers> Function(
      Iterable<
        CopyWith$Query$BulkMarkerIds$findSceneMarkers$scene_markers<
          Query$BulkMarkerIds$findSceneMarkers$scene_markers
        >
      >,
    )
    _fn,
  ) => call(
    scene_markers: _fn(
      _instance.scene_markers.map(
        (e) => CopyWith$Query$BulkMarkerIds$findSceneMarkers$scene_markers(
          e,
          (i) => i,
        ),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$BulkMarkerIds$findSceneMarkers<TRes>
    implements CopyWith$Query$BulkMarkerIds$findSceneMarkers<TRes> {
  _CopyWithStubImpl$Query$BulkMarkerIds$findSceneMarkers(this._res);

  TRes _res;

  call({
    int? count,
    List<Query$BulkMarkerIds$findSceneMarkers$scene_markers>? scene_markers,
    String? $__typename,
  }) => _res;

  scene_markers(_fn) => _res;
}

class Query$BulkMarkerIds$findSceneMarkers$scene_markers {
  Query$BulkMarkerIds$findSceneMarkers$scene_markers({
    required this.id,
    this.$__typename = 'SceneMarker',
  });

  factory Query$BulkMarkerIds$findSceneMarkers$scene_markers.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Query$BulkMarkerIds$findSceneMarkers$scene_markers(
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
    if (other is! Query$BulkMarkerIds$findSceneMarkers$scene_markers ||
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

extension UtilityExtension$Query$BulkMarkerIds$findSceneMarkers$scene_markers
    on Query$BulkMarkerIds$findSceneMarkers$scene_markers {
  CopyWith$Query$BulkMarkerIds$findSceneMarkers$scene_markers<
    Query$BulkMarkerIds$findSceneMarkers$scene_markers
  >
  get copyWith => CopyWith$Query$BulkMarkerIds$findSceneMarkers$scene_markers(
    this,
    (i) => i,
  );
}

abstract class CopyWith$Query$BulkMarkerIds$findSceneMarkers$scene_markers<
  TRes
> {
  factory CopyWith$Query$BulkMarkerIds$findSceneMarkers$scene_markers(
    Query$BulkMarkerIds$findSceneMarkers$scene_markers instance,
    TRes Function(Query$BulkMarkerIds$findSceneMarkers$scene_markers) then,
  ) = _CopyWithImpl$Query$BulkMarkerIds$findSceneMarkers$scene_markers;

  factory CopyWith$Query$BulkMarkerIds$findSceneMarkers$scene_markers.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$BulkMarkerIds$findSceneMarkers$scene_markers;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Query$BulkMarkerIds$findSceneMarkers$scene_markers<TRes>
    implements
        CopyWith$Query$BulkMarkerIds$findSceneMarkers$scene_markers<TRes> {
  _CopyWithImpl$Query$BulkMarkerIds$findSceneMarkers$scene_markers(
    this._instance,
    this._then,
  );

  final Query$BulkMarkerIds$findSceneMarkers$scene_markers _instance;

  final TRes Function(Query$BulkMarkerIds$findSceneMarkers$scene_markers) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$BulkMarkerIds$findSceneMarkers$scene_markers(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Query$BulkMarkerIds$findSceneMarkers$scene_markers<TRes>
    implements
        CopyWith$Query$BulkMarkerIds$findSceneMarkers$scene_markers<TRes> {
  _CopyWithStubImpl$Query$BulkMarkerIds$findSceneMarkers$scene_markers(
    this._res,
  );

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}

class Variables$Query$BulkEditScenes {
  factory Variables$Query$BulkEditScenes({
    Input$FindFilterType? filter,
    List<String>? ids,
  }) => Variables$Query$BulkEditScenes._({
    if (filter != null) r'filter': filter,
    if (ids != null) r'ids': ids,
  });

  Variables$Query$BulkEditScenes._(this._$data);

  factory Variables$Query$BulkEditScenes.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('filter')) {
      final l$filter = data['filter'];
      result$data['filter'] = l$filter == null
          ? null
          : Input$FindFilterType.fromJson((l$filter as Map<String, dynamic>));
    }
    if (data.containsKey('ids')) {
      final l$ids = data['ids'];
      result$data['ids'] = (l$ids as List<dynamic>?)
          ?.map((e) => (e as String))
          .toList();
    }
    return Variables$Query$BulkEditScenes._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$FindFilterType? get filter =>
      (_$data['filter'] as Input$FindFilterType?);

  List<String>? get ids => (_$data['ids'] as List<String>?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('filter')) {
      final l$filter = filter;
      result$data['filter'] = l$filter?.toJson();
    }
    if (_$data.containsKey('ids')) {
      final l$ids = ids;
      result$data['ids'] = l$ids?.map((e) => e).toList();
    }
    return result$data;
  }

  CopyWith$Variables$Query$BulkEditScenes<Variables$Query$BulkEditScenes>
  get copyWith => CopyWith$Variables$Query$BulkEditScenes(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$BulkEditScenes ||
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
    final l$ids = ids;
    return Object.hashAll([
      _$data.containsKey('filter') ? l$filter : const {},
      _$data.containsKey('ids')
          ? l$ids == null
                ? null
                : Object.hashAll(l$ids.map((v) => v))
          : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$BulkEditScenes<TRes> {
  factory CopyWith$Variables$Query$BulkEditScenes(
    Variables$Query$BulkEditScenes instance,
    TRes Function(Variables$Query$BulkEditScenes) then,
  ) = _CopyWithImpl$Variables$Query$BulkEditScenes;

  factory CopyWith$Variables$Query$BulkEditScenes.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$BulkEditScenes;

  TRes call({Input$FindFilterType? filter, List<String>? ids});
}

class _CopyWithImpl$Variables$Query$BulkEditScenes<TRes>
    implements CopyWith$Variables$Query$BulkEditScenes<TRes> {
  _CopyWithImpl$Variables$Query$BulkEditScenes(this._instance, this._then);

  final Variables$Query$BulkEditScenes _instance;

  final TRes Function(Variables$Query$BulkEditScenes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? filter = _undefined, Object? ids = _undefined}) => _then(
    Variables$Query$BulkEditScenes._({
      ..._instance._$data,
      if (filter != _undefined) 'filter': (filter as Input$FindFilterType?),
      if (ids != _undefined) 'ids': (ids as List<String>?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$BulkEditScenes<TRes>
    implements CopyWith$Variables$Query$BulkEditScenes<TRes> {
  _CopyWithStubImpl$Variables$Query$BulkEditScenes(this._res);

  TRes _res;

  call({Input$FindFilterType? filter, List<String>? ids}) => _res;
}

class Query$BulkEditScenes {
  Query$BulkEditScenes({required this.findScenes, this.$__typename = 'Query'});

  factory Query$BulkEditScenes.fromJson(Map<String, dynamic> json) {
    final l$findScenes = json['findScenes'];
    final l$$__typename = json['__typename'];
    return Query$BulkEditScenes(
      findScenes: Query$BulkEditScenes$findScenes.fromJson(
        (l$findScenes as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$BulkEditScenes$findScenes findScenes;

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
    if (other is! Query$BulkEditScenes || runtimeType != other.runtimeType) {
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

extension UtilityExtension$Query$BulkEditScenes on Query$BulkEditScenes {
  CopyWith$Query$BulkEditScenes<Query$BulkEditScenes> get copyWith =>
      CopyWith$Query$BulkEditScenes(this, (i) => i);
}

abstract class CopyWith$Query$BulkEditScenes<TRes> {
  factory CopyWith$Query$BulkEditScenes(
    Query$BulkEditScenes instance,
    TRes Function(Query$BulkEditScenes) then,
  ) = _CopyWithImpl$Query$BulkEditScenes;

  factory CopyWith$Query$BulkEditScenes.stub(TRes res) =
      _CopyWithStubImpl$Query$BulkEditScenes;

  TRes call({Query$BulkEditScenes$findScenes? findScenes, String? $__typename});
  CopyWith$Query$BulkEditScenes$findScenes<TRes> get findScenes;
}

class _CopyWithImpl$Query$BulkEditScenes<TRes>
    implements CopyWith$Query$BulkEditScenes<TRes> {
  _CopyWithImpl$Query$BulkEditScenes(this._instance, this._then);

  final Query$BulkEditScenes _instance;

  final TRes Function(Query$BulkEditScenes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findScenes = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$BulkEditScenes(
      findScenes: findScenes == _undefined || findScenes == null
          ? _instance.findScenes
          : (findScenes as Query$BulkEditScenes$findScenes),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$BulkEditScenes$findScenes<TRes> get findScenes {
    final local$findScenes = _instance.findScenes;
    return CopyWith$Query$BulkEditScenes$findScenes(
      local$findScenes,
      (e) => call(findScenes: e),
    );
  }
}

class _CopyWithStubImpl$Query$BulkEditScenes<TRes>
    implements CopyWith$Query$BulkEditScenes<TRes> {
  _CopyWithStubImpl$Query$BulkEditScenes(this._res);

  TRes _res;

  call({Query$BulkEditScenes$findScenes? findScenes, String? $__typename}) =>
      _res;

  CopyWith$Query$BulkEditScenes$findScenes<TRes> get findScenes =>
      CopyWith$Query$BulkEditScenes$findScenes.stub(_res);
}

const documentNodeQueryBulkEditScenes = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'BulkEditScenes'),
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
                      FragmentSpreadNode(
                        name: NameNode(value: 'SceneEdit'),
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
    fragmentDefinitionSceneEdit,
    fragmentDefinitionEditStashId,
  ],
);
Query$BulkEditScenes _parserFn$Query$BulkEditScenes(
  Map<String, dynamic> data,
) => Query$BulkEditScenes.fromJson(data);
typedef OnQueryComplete$Query$BulkEditScenes = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$BulkEditScenes?,
);

class Options$Query$BulkEditScenes
    extends graphql.QueryOptions<Query$BulkEditScenes> {
  Options$Query$BulkEditScenes({
    String? operationName,
    Variables$Query$BulkEditScenes? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$BulkEditScenes? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$BulkEditScenes? onComplete,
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
                 data == null ? null : _parserFn$Query$BulkEditScenes(data),
               ),
         onError: onError,
         document: documentNodeQueryBulkEditScenes,
         parserFn: _parserFn$Query$BulkEditScenes,
       );

  final OnQueryComplete$Query$BulkEditScenes? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$BulkEditScenes
    extends graphql.WatchQueryOptions<Query$BulkEditScenes> {
  WatchOptions$Query$BulkEditScenes({
    String? operationName,
    Variables$Query$BulkEditScenes? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$BulkEditScenes? typedOptimisticResult,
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
         document: documentNodeQueryBulkEditScenes,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$BulkEditScenes,
       );
}

class FetchMoreOptions$Query$BulkEditScenes extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$BulkEditScenes({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$BulkEditScenes? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryBulkEditScenes,
       );
}

extension ClientExtension$Query$BulkEditScenes on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$BulkEditScenes>> query$BulkEditScenes([
    Options$Query$BulkEditScenes? options,
  ]) async => await this.query(options ?? Options$Query$BulkEditScenes());

  graphql.ObservableQuery<Query$BulkEditScenes> watchQuery$BulkEditScenes([
    WatchOptions$Query$BulkEditScenes? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$BulkEditScenes());

  void writeQuery$BulkEditScenes({
    required Query$BulkEditScenes data,
    Variables$Query$BulkEditScenes? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryBulkEditScenes),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$BulkEditScenes? readQuery$BulkEditScenes({
    Variables$Query$BulkEditScenes? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryBulkEditScenes),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$BulkEditScenes.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$BulkEditScenes> useQuery$BulkEditScenes([
  Options$Query$BulkEditScenes? options,
]) => graphql_flutter.useQuery(options ?? Options$Query$BulkEditScenes());
graphql.ObservableQuery<Query$BulkEditScenes> useWatchQuery$BulkEditScenes([
  WatchOptions$Query$BulkEditScenes? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$BulkEditScenes(),
);

class Query$BulkEditScenes$Widget
    extends graphql_flutter.Query<Query$BulkEditScenes> {
  Query$BulkEditScenes$Widget({
    widgets.Key? key,
    Options$Query$BulkEditScenes? options,
    required graphql_flutter.QueryBuilder<Query$BulkEditScenes> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$BulkEditScenes(),
         builder: builder,
       );
}

class Query$BulkEditScenes$findScenes {
  Query$BulkEditScenes$findScenes({
    required this.scenes,
    this.$__typename = 'FindScenesResultType',
  });

  factory Query$BulkEditScenes$findScenes.fromJson(Map<String, dynamic> json) {
    final l$scenes = json['scenes'];
    final l$$__typename = json['__typename'];
    return Query$BulkEditScenes$findScenes(
      scenes: (l$scenes as List<dynamic>)
          .map((e) => Fragment$SceneEdit.fromJson((e as Map<String, dynamic>)))
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Fragment$SceneEdit> scenes;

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
    if (other is! Query$BulkEditScenes$findScenes ||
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

extension UtilityExtension$Query$BulkEditScenes$findScenes
    on Query$BulkEditScenes$findScenes {
  CopyWith$Query$BulkEditScenes$findScenes<Query$BulkEditScenes$findScenes>
  get copyWith => CopyWith$Query$BulkEditScenes$findScenes(this, (i) => i);
}

abstract class CopyWith$Query$BulkEditScenes$findScenes<TRes> {
  factory CopyWith$Query$BulkEditScenes$findScenes(
    Query$BulkEditScenes$findScenes instance,
    TRes Function(Query$BulkEditScenes$findScenes) then,
  ) = _CopyWithImpl$Query$BulkEditScenes$findScenes;

  factory CopyWith$Query$BulkEditScenes$findScenes.stub(TRes res) =
      _CopyWithStubImpl$Query$BulkEditScenes$findScenes;

  TRes call({List<Fragment$SceneEdit>? scenes, String? $__typename});
  TRes scenes(
    Iterable<Fragment$SceneEdit> Function(
      Iterable<CopyWith$Fragment$SceneEdit<Fragment$SceneEdit>>,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$BulkEditScenes$findScenes<TRes>
    implements CopyWith$Query$BulkEditScenes$findScenes<TRes> {
  _CopyWithImpl$Query$BulkEditScenes$findScenes(this._instance, this._then);

  final Query$BulkEditScenes$findScenes _instance;

  final TRes Function(Query$BulkEditScenes$findScenes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? scenes = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$BulkEditScenes$findScenes(
          scenes: scenes == _undefined || scenes == null
              ? _instance.scenes
              : (scenes as List<Fragment$SceneEdit>),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );

  TRes scenes(
    Iterable<Fragment$SceneEdit> Function(
      Iterable<CopyWith$Fragment$SceneEdit<Fragment$SceneEdit>>,
    )
    _fn,
  ) => call(
    scenes: _fn(
      _instance.scenes.map((e) => CopyWith$Fragment$SceneEdit(e, (i) => i)),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$BulkEditScenes$findScenes<TRes>
    implements CopyWith$Query$BulkEditScenes$findScenes<TRes> {
  _CopyWithStubImpl$Query$BulkEditScenes$findScenes(this._res);

  TRes _res;

  call({List<Fragment$SceneEdit>? scenes, String? $__typename}) => _res;

  scenes(_fn) => _res;
}

class Variables$Query$BulkEditImages {
  factory Variables$Query$BulkEditImages({
    Input$FindFilterType? filter,
    List<String>? ids,
  }) => Variables$Query$BulkEditImages._({
    if (filter != null) r'filter': filter,
    if (ids != null) r'ids': ids,
  });

  Variables$Query$BulkEditImages._(this._$data);

  factory Variables$Query$BulkEditImages.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('filter')) {
      final l$filter = data['filter'];
      result$data['filter'] = l$filter == null
          ? null
          : Input$FindFilterType.fromJson((l$filter as Map<String, dynamic>));
    }
    if (data.containsKey('ids')) {
      final l$ids = data['ids'];
      result$data['ids'] = (l$ids as List<dynamic>?)
          ?.map((e) => (e as String))
          .toList();
    }
    return Variables$Query$BulkEditImages._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$FindFilterType? get filter =>
      (_$data['filter'] as Input$FindFilterType?);

  List<String>? get ids => (_$data['ids'] as List<String>?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('filter')) {
      final l$filter = filter;
      result$data['filter'] = l$filter?.toJson();
    }
    if (_$data.containsKey('ids')) {
      final l$ids = ids;
      result$data['ids'] = l$ids?.map((e) => e).toList();
    }
    return result$data;
  }

  CopyWith$Variables$Query$BulkEditImages<Variables$Query$BulkEditImages>
  get copyWith => CopyWith$Variables$Query$BulkEditImages(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$BulkEditImages ||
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
    final l$ids = ids;
    return Object.hashAll([
      _$data.containsKey('filter') ? l$filter : const {},
      _$data.containsKey('ids')
          ? l$ids == null
                ? null
                : Object.hashAll(l$ids.map((v) => v))
          : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$BulkEditImages<TRes> {
  factory CopyWith$Variables$Query$BulkEditImages(
    Variables$Query$BulkEditImages instance,
    TRes Function(Variables$Query$BulkEditImages) then,
  ) = _CopyWithImpl$Variables$Query$BulkEditImages;

  factory CopyWith$Variables$Query$BulkEditImages.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$BulkEditImages;

  TRes call({Input$FindFilterType? filter, List<String>? ids});
}

class _CopyWithImpl$Variables$Query$BulkEditImages<TRes>
    implements CopyWith$Variables$Query$BulkEditImages<TRes> {
  _CopyWithImpl$Variables$Query$BulkEditImages(this._instance, this._then);

  final Variables$Query$BulkEditImages _instance;

  final TRes Function(Variables$Query$BulkEditImages) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? filter = _undefined, Object? ids = _undefined}) => _then(
    Variables$Query$BulkEditImages._({
      ..._instance._$data,
      if (filter != _undefined) 'filter': (filter as Input$FindFilterType?),
      if (ids != _undefined) 'ids': (ids as List<String>?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$BulkEditImages<TRes>
    implements CopyWith$Variables$Query$BulkEditImages<TRes> {
  _CopyWithStubImpl$Variables$Query$BulkEditImages(this._res);

  TRes _res;

  call({Input$FindFilterType? filter, List<String>? ids}) => _res;
}

class Query$BulkEditImages {
  Query$BulkEditImages({required this.findImages, this.$__typename = 'Query'});

  factory Query$BulkEditImages.fromJson(Map<String, dynamic> json) {
    final l$findImages = json['findImages'];
    final l$$__typename = json['__typename'];
    return Query$BulkEditImages(
      findImages: Query$BulkEditImages$findImages.fromJson(
        (l$findImages as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$BulkEditImages$findImages findImages;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findImages = findImages;
    _resultData['findImages'] = l$findImages.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findImages = findImages;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findImages, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$BulkEditImages || runtimeType != other.runtimeType) {
      return false;
    }
    final l$findImages = findImages;
    final lOther$findImages = other.findImages;
    if (l$findImages != lOther$findImages) {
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

extension UtilityExtension$Query$BulkEditImages on Query$BulkEditImages {
  CopyWith$Query$BulkEditImages<Query$BulkEditImages> get copyWith =>
      CopyWith$Query$BulkEditImages(this, (i) => i);
}

abstract class CopyWith$Query$BulkEditImages<TRes> {
  factory CopyWith$Query$BulkEditImages(
    Query$BulkEditImages instance,
    TRes Function(Query$BulkEditImages) then,
  ) = _CopyWithImpl$Query$BulkEditImages;

  factory CopyWith$Query$BulkEditImages.stub(TRes res) =
      _CopyWithStubImpl$Query$BulkEditImages;

  TRes call({Query$BulkEditImages$findImages? findImages, String? $__typename});
  CopyWith$Query$BulkEditImages$findImages<TRes> get findImages;
}

class _CopyWithImpl$Query$BulkEditImages<TRes>
    implements CopyWith$Query$BulkEditImages<TRes> {
  _CopyWithImpl$Query$BulkEditImages(this._instance, this._then);

  final Query$BulkEditImages _instance;

  final TRes Function(Query$BulkEditImages) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findImages = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$BulkEditImages(
      findImages: findImages == _undefined || findImages == null
          ? _instance.findImages
          : (findImages as Query$BulkEditImages$findImages),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$BulkEditImages$findImages<TRes> get findImages {
    final local$findImages = _instance.findImages;
    return CopyWith$Query$BulkEditImages$findImages(
      local$findImages,
      (e) => call(findImages: e),
    );
  }
}

class _CopyWithStubImpl$Query$BulkEditImages<TRes>
    implements CopyWith$Query$BulkEditImages<TRes> {
  _CopyWithStubImpl$Query$BulkEditImages(this._res);

  TRes _res;

  call({Query$BulkEditImages$findImages? findImages, String? $__typename}) =>
      _res;

  CopyWith$Query$BulkEditImages$findImages<TRes> get findImages =>
      CopyWith$Query$BulkEditImages$findImages.stub(_res);
}

const documentNodeQueryBulkEditImages = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'BulkEditImages'),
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
            name: NameNode(value: 'findImages'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: VariableNode(name: NameNode(value: 'filter')),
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
                  name: NameNode(value: 'images'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FragmentSpreadNode(
                        name: NameNode(value: 'ImageEdit'),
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
    fragmentDefinitionImageEdit,
  ],
);
Query$BulkEditImages _parserFn$Query$BulkEditImages(
  Map<String, dynamic> data,
) => Query$BulkEditImages.fromJson(data);
typedef OnQueryComplete$Query$BulkEditImages = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$BulkEditImages?,
);

class Options$Query$BulkEditImages
    extends graphql.QueryOptions<Query$BulkEditImages> {
  Options$Query$BulkEditImages({
    String? operationName,
    Variables$Query$BulkEditImages? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$BulkEditImages? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$BulkEditImages? onComplete,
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
                 data == null ? null : _parserFn$Query$BulkEditImages(data),
               ),
         onError: onError,
         document: documentNodeQueryBulkEditImages,
         parserFn: _parserFn$Query$BulkEditImages,
       );

  final OnQueryComplete$Query$BulkEditImages? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$BulkEditImages
    extends graphql.WatchQueryOptions<Query$BulkEditImages> {
  WatchOptions$Query$BulkEditImages({
    String? operationName,
    Variables$Query$BulkEditImages? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$BulkEditImages? typedOptimisticResult,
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
         document: documentNodeQueryBulkEditImages,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$BulkEditImages,
       );
}

class FetchMoreOptions$Query$BulkEditImages extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$BulkEditImages({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$BulkEditImages? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryBulkEditImages,
       );
}

extension ClientExtension$Query$BulkEditImages on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$BulkEditImages>> query$BulkEditImages([
    Options$Query$BulkEditImages? options,
  ]) async => await this.query(options ?? Options$Query$BulkEditImages());

  graphql.ObservableQuery<Query$BulkEditImages> watchQuery$BulkEditImages([
    WatchOptions$Query$BulkEditImages? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$BulkEditImages());

  void writeQuery$BulkEditImages({
    required Query$BulkEditImages data,
    Variables$Query$BulkEditImages? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryBulkEditImages),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$BulkEditImages? readQuery$BulkEditImages({
    Variables$Query$BulkEditImages? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryBulkEditImages),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$BulkEditImages.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$BulkEditImages> useQuery$BulkEditImages([
  Options$Query$BulkEditImages? options,
]) => graphql_flutter.useQuery(options ?? Options$Query$BulkEditImages());
graphql.ObservableQuery<Query$BulkEditImages> useWatchQuery$BulkEditImages([
  WatchOptions$Query$BulkEditImages? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$BulkEditImages(),
);

class Query$BulkEditImages$Widget
    extends graphql_flutter.Query<Query$BulkEditImages> {
  Query$BulkEditImages$Widget({
    widgets.Key? key,
    Options$Query$BulkEditImages? options,
    required graphql_flutter.QueryBuilder<Query$BulkEditImages> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$BulkEditImages(),
         builder: builder,
       );
}

class Query$BulkEditImages$findImages {
  Query$BulkEditImages$findImages({
    required this.images,
    this.$__typename = 'FindImagesResultType',
  });

  factory Query$BulkEditImages$findImages.fromJson(Map<String, dynamic> json) {
    final l$images = json['images'];
    final l$$__typename = json['__typename'];
    return Query$BulkEditImages$findImages(
      images: (l$images as List<dynamic>)
          .map((e) => Fragment$ImageEdit.fromJson((e as Map<String, dynamic>)))
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Fragment$ImageEdit> images;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$images = images;
    _resultData['images'] = l$images.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$images = images;
    final l$$__typename = $__typename;
    return Object.hashAll([
      Object.hashAll(l$images.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$BulkEditImages$findImages ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$images = images;
    final lOther$images = other.images;
    if (l$images.length != lOther$images.length) {
      return false;
    }
    for (int i = 0; i < l$images.length; i++) {
      final l$images$entry = l$images[i];
      final lOther$images$entry = lOther$images[i];
      if (l$images$entry != lOther$images$entry) {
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

extension UtilityExtension$Query$BulkEditImages$findImages
    on Query$BulkEditImages$findImages {
  CopyWith$Query$BulkEditImages$findImages<Query$BulkEditImages$findImages>
  get copyWith => CopyWith$Query$BulkEditImages$findImages(this, (i) => i);
}

abstract class CopyWith$Query$BulkEditImages$findImages<TRes> {
  factory CopyWith$Query$BulkEditImages$findImages(
    Query$BulkEditImages$findImages instance,
    TRes Function(Query$BulkEditImages$findImages) then,
  ) = _CopyWithImpl$Query$BulkEditImages$findImages;

  factory CopyWith$Query$BulkEditImages$findImages.stub(TRes res) =
      _CopyWithStubImpl$Query$BulkEditImages$findImages;

  TRes call({List<Fragment$ImageEdit>? images, String? $__typename});
  TRes images(
    Iterable<Fragment$ImageEdit> Function(
      Iterable<CopyWith$Fragment$ImageEdit<Fragment$ImageEdit>>,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$BulkEditImages$findImages<TRes>
    implements CopyWith$Query$BulkEditImages$findImages<TRes> {
  _CopyWithImpl$Query$BulkEditImages$findImages(this._instance, this._then);

  final Query$BulkEditImages$findImages _instance;

  final TRes Function(Query$BulkEditImages$findImages) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? images = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$BulkEditImages$findImages(
          images: images == _undefined || images == null
              ? _instance.images
              : (images as List<Fragment$ImageEdit>),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );

  TRes images(
    Iterable<Fragment$ImageEdit> Function(
      Iterable<CopyWith$Fragment$ImageEdit<Fragment$ImageEdit>>,
    )
    _fn,
  ) => call(
    images: _fn(
      _instance.images.map((e) => CopyWith$Fragment$ImageEdit(e, (i) => i)),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$BulkEditImages$findImages<TRes>
    implements CopyWith$Query$BulkEditImages$findImages<TRes> {
  _CopyWithStubImpl$Query$BulkEditImages$findImages(this._res);

  TRes _res;

  call({List<Fragment$ImageEdit>? images, String? $__typename}) => _res;

  images(_fn) => _res;
}

class Variables$Query$BulkEditGalleries {
  factory Variables$Query$BulkEditGalleries({
    Input$FindFilterType? filter,
    List<String>? ids,
  }) => Variables$Query$BulkEditGalleries._({
    if (filter != null) r'filter': filter,
    if (ids != null) r'ids': ids,
  });

  Variables$Query$BulkEditGalleries._(this._$data);

  factory Variables$Query$BulkEditGalleries.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('filter')) {
      final l$filter = data['filter'];
      result$data['filter'] = l$filter == null
          ? null
          : Input$FindFilterType.fromJson((l$filter as Map<String, dynamic>));
    }
    if (data.containsKey('ids')) {
      final l$ids = data['ids'];
      result$data['ids'] = (l$ids as List<dynamic>?)
          ?.map((e) => (e as String))
          .toList();
    }
    return Variables$Query$BulkEditGalleries._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$FindFilterType? get filter =>
      (_$data['filter'] as Input$FindFilterType?);

  List<String>? get ids => (_$data['ids'] as List<String>?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('filter')) {
      final l$filter = filter;
      result$data['filter'] = l$filter?.toJson();
    }
    if (_$data.containsKey('ids')) {
      final l$ids = ids;
      result$data['ids'] = l$ids?.map((e) => e).toList();
    }
    return result$data;
  }

  CopyWith$Variables$Query$BulkEditGalleries<Variables$Query$BulkEditGalleries>
  get copyWith => CopyWith$Variables$Query$BulkEditGalleries(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$BulkEditGalleries ||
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
    final l$ids = ids;
    return Object.hashAll([
      _$data.containsKey('filter') ? l$filter : const {},
      _$data.containsKey('ids')
          ? l$ids == null
                ? null
                : Object.hashAll(l$ids.map((v) => v))
          : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$BulkEditGalleries<TRes> {
  factory CopyWith$Variables$Query$BulkEditGalleries(
    Variables$Query$BulkEditGalleries instance,
    TRes Function(Variables$Query$BulkEditGalleries) then,
  ) = _CopyWithImpl$Variables$Query$BulkEditGalleries;

  factory CopyWith$Variables$Query$BulkEditGalleries.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$BulkEditGalleries;

  TRes call({Input$FindFilterType? filter, List<String>? ids});
}

class _CopyWithImpl$Variables$Query$BulkEditGalleries<TRes>
    implements CopyWith$Variables$Query$BulkEditGalleries<TRes> {
  _CopyWithImpl$Variables$Query$BulkEditGalleries(this._instance, this._then);

  final Variables$Query$BulkEditGalleries _instance;

  final TRes Function(Variables$Query$BulkEditGalleries) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? filter = _undefined, Object? ids = _undefined}) => _then(
    Variables$Query$BulkEditGalleries._({
      ..._instance._$data,
      if (filter != _undefined) 'filter': (filter as Input$FindFilterType?),
      if (ids != _undefined) 'ids': (ids as List<String>?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$BulkEditGalleries<TRes>
    implements CopyWith$Variables$Query$BulkEditGalleries<TRes> {
  _CopyWithStubImpl$Variables$Query$BulkEditGalleries(this._res);

  TRes _res;

  call({Input$FindFilterType? filter, List<String>? ids}) => _res;
}

class Query$BulkEditGalleries {
  Query$BulkEditGalleries({
    required this.findGalleries,
    this.$__typename = 'Query',
  });

  factory Query$BulkEditGalleries.fromJson(Map<String, dynamic> json) {
    final l$findGalleries = json['findGalleries'];
    final l$$__typename = json['__typename'];
    return Query$BulkEditGalleries(
      findGalleries: Query$BulkEditGalleries$findGalleries.fromJson(
        (l$findGalleries as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$BulkEditGalleries$findGalleries findGalleries;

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
    if (other is! Query$BulkEditGalleries || runtimeType != other.runtimeType) {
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

extension UtilityExtension$Query$BulkEditGalleries on Query$BulkEditGalleries {
  CopyWith$Query$BulkEditGalleries<Query$BulkEditGalleries> get copyWith =>
      CopyWith$Query$BulkEditGalleries(this, (i) => i);
}

abstract class CopyWith$Query$BulkEditGalleries<TRes> {
  factory CopyWith$Query$BulkEditGalleries(
    Query$BulkEditGalleries instance,
    TRes Function(Query$BulkEditGalleries) then,
  ) = _CopyWithImpl$Query$BulkEditGalleries;

  factory CopyWith$Query$BulkEditGalleries.stub(TRes res) =
      _CopyWithStubImpl$Query$BulkEditGalleries;

  TRes call({
    Query$BulkEditGalleries$findGalleries? findGalleries,
    String? $__typename,
  });
  CopyWith$Query$BulkEditGalleries$findGalleries<TRes> get findGalleries;
}

class _CopyWithImpl$Query$BulkEditGalleries<TRes>
    implements CopyWith$Query$BulkEditGalleries<TRes> {
  _CopyWithImpl$Query$BulkEditGalleries(this._instance, this._then);

  final Query$BulkEditGalleries _instance;

  final TRes Function(Query$BulkEditGalleries) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findGalleries = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$BulkEditGalleries(
      findGalleries: findGalleries == _undefined || findGalleries == null
          ? _instance.findGalleries
          : (findGalleries as Query$BulkEditGalleries$findGalleries),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$BulkEditGalleries$findGalleries<TRes> get findGalleries {
    final local$findGalleries = _instance.findGalleries;
    return CopyWith$Query$BulkEditGalleries$findGalleries(
      local$findGalleries,
      (e) => call(findGalleries: e),
    );
  }
}

class _CopyWithStubImpl$Query$BulkEditGalleries<TRes>
    implements CopyWith$Query$BulkEditGalleries<TRes> {
  _CopyWithStubImpl$Query$BulkEditGalleries(this._res);

  TRes _res;

  call({
    Query$BulkEditGalleries$findGalleries? findGalleries,
    String? $__typename,
  }) => _res;

  CopyWith$Query$BulkEditGalleries$findGalleries<TRes> get findGalleries =>
      CopyWith$Query$BulkEditGalleries$findGalleries.stub(_res);
}

const documentNodeQueryBulkEditGalleries = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'BulkEditGalleries'),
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
                      FragmentSpreadNode(
                        name: NameNode(value: 'GalleryEdit'),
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
    fragmentDefinitionGalleryEdit,
  ],
);
Query$BulkEditGalleries _parserFn$Query$BulkEditGalleries(
  Map<String, dynamic> data,
) => Query$BulkEditGalleries.fromJson(data);
typedef OnQueryComplete$Query$BulkEditGalleries = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$BulkEditGalleries?,
);

class Options$Query$BulkEditGalleries
    extends graphql.QueryOptions<Query$BulkEditGalleries> {
  Options$Query$BulkEditGalleries({
    String? operationName,
    Variables$Query$BulkEditGalleries? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$BulkEditGalleries? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$BulkEditGalleries? onComplete,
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
                 data == null ? null : _parserFn$Query$BulkEditGalleries(data),
               ),
         onError: onError,
         document: documentNodeQueryBulkEditGalleries,
         parserFn: _parserFn$Query$BulkEditGalleries,
       );

  final OnQueryComplete$Query$BulkEditGalleries? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$BulkEditGalleries
    extends graphql.WatchQueryOptions<Query$BulkEditGalleries> {
  WatchOptions$Query$BulkEditGalleries({
    String? operationName,
    Variables$Query$BulkEditGalleries? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$BulkEditGalleries? typedOptimisticResult,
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
         document: documentNodeQueryBulkEditGalleries,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$BulkEditGalleries,
       );
}

class FetchMoreOptions$Query$BulkEditGalleries
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$BulkEditGalleries({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$BulkEditGalleries? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryBulkEditGalleries,
       );
}

extension ClientExtension$Query$BulkEditGalleries on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$BulkEditGalleries>> query$BulkEditGalleries([
    Options$Query$BulkEditGalleries? options,
  ]) async => await this.query(options ?? Options$Query$BulkEditGalleries());

  graphql.ObservableQuery<Query$BulkEditGalleries>
  watchQuery$BulkEditGalleries([
    WatchOptions$Query$BulkEditGalleries? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$BulkEditGalleries());

  void writeQuery$BulkEditGalleries({
    required Query$BulkEditGalleries data,
    Variables$Query$BulkEditGalleries? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(
        document: documentNodeQueryBulkEditGalleries,
      ),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$BulkEditGalleries? readQuery$BulkEditGalleries({
    Variables$Query$BulkEditGalleries? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryBulkEditGalleries,
        ),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$BulkEditGalleries.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$BulkEditGalleries>
useQuery$BulkEditGalleries([Options$Query$BulkEditGalleries? options]) =>
    graphql_flutter.useQuery(options ?? Options$Query$BulkEditGalleries());
graphql.ObservableQuery<Query$BulkEditGalleries>
useWatchQuery$BulkEditGalleries([
  WatchOptions$Query$BulkEditGalleries? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$BulkEditGalleries(),
);

class Query$BulkEditGalleries$Widget
    extends graphql_flutter.Query<Query$BulkEditGalleries> {
  Query$BulkEditGalleries$Widget({
    widgets.Key? key,
    Options$Query$BulkEditGalleries? options,
    required graphql_flutter.QueryBuilder<Query$BulkEditGalleries> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$BulkEditGalleries(),
         builder: builder,
       );
}

class Query$BulkEditGalleries$findGalleries {
  Query$BulkEditGalleries$findGalleries({
    required this.galleries,
    this.$__typename = 'FindGalleriesResultType',
  });

  factory Query$BulkEditGalleries$findGalleries.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$galleries = json['galleries'];
    final l$$__typename = json['__typename'];
    return Query$BulkEditGalleries$findGalleries(
      galleries: (l$galleries as List<dynamic>)
          .map(
            (e) => Fragment$GalleryEdit.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Fragment$GalleryEdit> galleries;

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
    if (other is! Query$BulkEditGalleries$findGalleries ||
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

extension UtilityExtension$Query$BulkEditGalleries$findGalleries
    on Query$BulkEditGalleries$findGalleries {
  CopyWith$Query$BulkEditGalleries$findGalleries<
    Query$BulkEditGalleries$findGalleries
  >
  get copyWith =>
      CopyWith$Query$BulkEditGalleries$findGalleries(this, (i) => i);
}

abstract class CopyWith$Query$BulkEditGalleries$findGalleries<TRes> {
  factory CopyWith$Query$BulkEditGalleries$findGalleries(
    Query$BulkEditGalleries$findGalleries instance,
    TRes Function(Query$BulkEditGalleries$findGalleries) then,
  ) = _CopyWithImpl$Query$BulkEditGalleries$findGalleries;

  factory CopyWith$Query$BulkEditGalleries$findGalleries.stub(TRes res) =
      _CopyWithStubImpl$Query$BulkEditGalleries$findGalleries;

  TRes call({List<Fragment$GalleryEdit>? galleries, String? $__typename});
  TRes galleries(
    Iterable<Fragment$GalleryEdit> Function(
      Iterable<CopyWith$Fragment$GalleryEdit<Fragment$GalleryEdit>>,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$BulkEditGalleries$findGalleries<TRes>
    implements CopyWith$Query$BulkEditGalleries$findGalleries<TRes> {
  _CopyWithImpl$Query$BulkEditGalleries$findGalleries(
    this._instance,
    this._then,
  );

  final Query$BulkEditGalleries$findGalleries _instance;

  final TRes Function(Query$BulkEditGalleries$findGalleries) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? galleries = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$BulkEditGalleries$findGalleries(
      galleries: galleries == _undefined || galleries == null
          ? _instance.galleries
          : (galleries as List<Fragment$GalleryEdit>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes galleries(
    Iterable<Fragment$GalleryEdit> Function(
      Iterable<CopyWith$Fragment$GalleryEdit<Fragment$GalleryEdit>>,
    )
    _fn,
  ) => call(
    galleries: _fn(
      _instance.galleries.map(
        (e) => CopyWith$Fragment$GalleryEdit(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$BulkEditGalleries$findGalleries<TRes>
    implements CopyWith$Query$BulkEditGalleries$findGalleries<TRes> {
  _CopyWithStubImpl$Query$BulkEditGalleries$findGalleries(this._res);

  TRes _res;

  call({List<Fragment$GalleryEdit>? galleries, String? $__typename}) => _res;

  galleries(_fn) => _res;
}

class Variables$Query$BulkEditPerformers {
  factory Variables$Query$BulkEditPerformers({
    Input$FindFilterType? filter,
    List<String>? ids,
  }) => Variables$Query$BulkEditPerformers._({
    if (filter != null) r'filter': filter,
    if (ids != null) r'ids': ids,
  });

  Variables$Query$BulkEditPerformers._(this._$data);

  factory Variables$Query$BulkEditPerformers.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('filter')) {
      final l$filter = data['filter'];
      result$data['filter'] = l$filter == null
          ? null
          : Input$FindFilterType.fromJson((l$filter as Map<String, dynamic>));
    }
    if (data.containsKey('ids')) {
      final l$ids = data['ids'];
      result$data['ids'] = (l$ids as List<dynamic>?)
          ?.map((e) => (e as String))
          .toList();
    }
    return Variables$Query$BulkEditPerformers._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$FindFilterType? get filter =>
      (_$data['filter'] as Input$FindFilterType?);

  List<String>? get ids => (_$data['ids'] as List<String>?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('filter')) {
      final l$filter = filter;
      result$data['filter'] = l$filter?.toJson();
    }
    if (_$data.containsKey('ids')) {
      final l$ids = ids;
      result$data['ids'] = l$ids?.map((e) => e).toList();
    }
    return result$data;
  }

  CopyWith$Variables$Query$BulkEditPerformers<
    Variables$Query$BulkEditPerformers
  >
  get copyWith => CopyWith$Variables$Query$BulkEditPerformers(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$BulkEditPerformers ||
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
    final l$ids = ids;
    return Object.hashAll([
      _$data.containsKey('filter') ? l$filter : const {},
      _$data.containsKey('ids')
          ? l$ids == null
                ? null
                : Object.hashAll(l$ids.map((v) => v))
          : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$BulkEditPerformers<TRes> {
  factory CopyWith$Variables$Query$BulkEditPerformers(
    Variables$Query$BulkEditPerformers instance,
    TRes Function(Variables$Query$BulkEditPerformers) then,
  ) = _CopyWithImpl$Variables$Query$BulkEditPerformers;

  factory CopyWith$Variables$Query$BulkEditPerformers.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$BulkEditPerformers;

  TRes call({Input$FindFilterType? filter, List<String>? ids});
}

class _CopyWithImpl$Variables$Query$BulkEditPerformers<TRes>
    implements CopyWith$Variables$Query$BulkEditPerformers<TRes> {
  _CopyWithImpl$Variables$Query$BulkEditPerformers(this._instance, this._then);

  final Variables$Query$BulkEditPerformers _instance;

  final TRes Function(Variables$Query$BulkEditPerformers) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? filter = _undefined, Object? ids = _undefined}) => _then(
    Variables$Query$BulkEditPerformers._({
      ..._instance._$data,
      if (filter != _undefined) 'filter': (filter as Input$FindFilterType?),
      if (ids != _undefined) 'ids': (ids as List<String>?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$BulkEditPerformers<TRes>
    implements CopyWith$Variables$Query$BulkEditPerformers<TRes> {
  _CopyWithStubImpl$Variables$Query$BulkEditPerformers(this._res);

  TRes _res;

  call({Input$FindFilterType? filter, List<String>? ids}) => _res;
}

class Query$BulkEditPerformers {
  Query$BulkEditPerformers({
    required this.findPerformers,
    this.$__typename = 'Query',
  });

  factory Query$BulkEditPerformers.fromJson(Map<String, dynamic> json) {
    final l$findPerformers = json['findPerformers'];
    final l$$__typename = json['__typename'];
    return Query$BulkEditPerformers(
      findPerformers: Query$BulkEditPerformers$findPerformers.fromJson(
        (l$findPerformers as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$BulkEditPerformers$findPerformers findPerformers;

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
    if (other is! Query$BulkEditPerformers ||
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

extension UtilityExtension$Query$BulkEditPerformers
    on Query$BulkEditPerformers {
  CopyWith$Query$BulkEditPerformers<Query$BulkEditPerformers> get copyWith =>
      CopyWith$Query$BulkEditPerformers(this, (i) => i);
}

abstract class CopyWith$Query$BulkEditPerformers<TRes> {
  factory CopyWith$Query$BulkEditPerformers(
    Query$BulkEditPerformers instance,
    TRes Function(Query$BulkEditPerformers) then,
  ) = _CopyWithImpl$Query$BulkEditPerformers;

  factory CopyWith$Query$BulkEditPerformers.stub(TRes res) =
      _CopyWithStubImpl$Query$BulkEditPerformers;

  TRes call({
    Query$BulkEditPerformers$findPerformers? findPerformers,
    String? $__typename,
  });
  CopyWith$Query$BulkEditPerformers$findPerformers<TRes> get findPerformers;
}

class _CopyWithImpl$Query$BulkEditPerformers<TRes>
    implements CopyWith$Query$BulkEditPerformers<TRes> {
  _CopyWithImpl$Query$BulkEditPerformers(this._instance, this._then);

  final Query$BulkEditPerformers _instance;

  final TRes Function(Query$BulkEditPerformers) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findPerformers = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$BulkEditPerformers(
      findPerformers: findPerformers == _undefined || findPerformers == null
          ? _instance.findPerformers
          : (findPerformers as Query$BulkEditPerformers$findPerformers),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$BulkEditPerformers$findPerformers<TRes> get findPerformers {
    final local$findPerformers = _instance.findPerformers;
    return CopyWith$Query$BulkEditPerformers$findPerformers(
      local$findPerformers,
      (e) => call(findPerformers: e),
    );
  }
}

class _CopyWithStubImpl$Query$BulkEditPerformers<TRes>
    implements CopyWith$Query$BulkEditPerformers<TRes> {
  _CopyWithStubImpl$Query$BulkEditPerformers(this._res);

  TRes _res;

  call({
    Query$BulkEditPerformers$findPerformers? findPerformers,
    String? $__typename,
  }) => _res;

  CopyWith$Query$BulkEditPerformers$findPerformers<TRes> get findPerformers =>
      CopyWith$Query$BulkEditPerformers$findPerformers.stub(_res);
}

const documentNodeQueryBulkEditPerformers = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'BulkEditPerformers'),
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
            name: NameNode(value: 'findPerformers'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: VariableNode(name: NameNode(value: 'filter')),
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
                  name: NameNode(value: 'performers'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FragmentSpreadNode(
                        name: NameNode(value: 'PerformerEdit'),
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
    fragmentDefinitionPerformerEdit,
    fragmentDefinitionEditStashId,
  ],
);
Query$BulkEditPerformers _parserFn$Query$BulkEditPerformers(
  Map<String, dynamic> data,
) => Query$BulkEditPerformers.fromJson(data);
typedef OnQueryComplete$Query$BulkEditPerformers = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$BulkEditPerformers?,
);

class Options$Query$BulkEditPerformers
    extends graphql.QueryOptions<Query$BulkEditPerformers> {
  Options$Query$BulkEditPerformers({
    String? operationName,
    Variables$Query$BulkEditPerformers? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$BulkEditPerformers? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$BulkEditPerformers? onComplete,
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
                 data == null ? null : _parserFn$Query$BulkEditPerformers(data),
               ),
         onError: onError,
         document: documentNodeQueryBulkEditPerformers,
         parserFn: _parserFn$Query$BulkEditPerformers,
       );

  final OnQueryComplete$Query$BulkEditPerformers? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$BulkEditPerformers
    extends graphql.WatchQueryOptions<Query$BulkEditPerformers> {
  WatchOptions$Query$BulkEditPerformers({
    String? operationName,
    Variables$Query$BulkEditPerformers? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$BulkEditPerformers? typedOptimisticResult,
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
         document: documentNodeQueryBulkEditPerformers,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$BulkEditPerformers,
       );
}

class FetchMoreOptions$Query$BulkEditPerformers
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$BulkEditPerformers({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$BulkEditPerformers? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryBulkEditPerformers,
       );
}

extension ClientExtension$Query$BulkEditPerformers on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$BulkEditPerformers>>
  query$BulkEditPerformers([Options$Query$BulkEditPerformers? options]) async =>
      await this.query(options ?? Options$Query$BulkEditPerformers());

  graphql.ObservableQuery<Query$BulkEditPerformers>
  watchQuery$BulkEditPerformers([
    WatchOptions$Query$BulkEditPerformers? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$BulkEditPerformers());

  void writeQuery$BulkEditPerformers({
    required Query$BulkEditPerformers data,
    Variables$Query$BulkEditPerformers? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(
        document: documentNodeQueryBulkEditPerformers,
      ),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$BulkEditPerformers? readQuery$BulkEditPerformers({
    Variables$Query$BulkEditPerformers? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryBulkEditPerformers,
        ),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$BulkEditPerformers.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$BulkEditPerformers>
useQuery$BulkEditPerformers([Options$Query$BulkEditPerformers? options]) =>
    graphql_flutter.useQuery(options ?? Options$Query$BulkEditPerformers());
graphql.ObservableQuery<Query$BulkEditPerformers>
useWatchQuery$BulkEditPerformers([
  WatchOptions$Query$BulkEditPerformers? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$BulkEditPerformers(),
);

class Query$BulkEditPerformers$Widget
    extends graphql_flutter.Query<Query$BulkEditPerformers> {
  Query$BulkEditPerformers$Widget({
    widgets.Key? key,
    Options$Query$BulkEditPerformers? options,
    required graphql_flutter.QueryBuilder<Query$BulkEditPerformers> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$BulkEditPerformers(),
         builder: builder,
       );
}

class Query$BulkEditPerformers$findPerformers {
  Query$BulkEditPerformers$findPerformers({
    required this.performers,
    this.$__typename = 'FindPerformersResultType',
  });

  factory Query$BulkEditPerformers$findPerformers.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$performers = json['performers'];
    final l$$__typename = json['__typename'];
    return Query$BulkEditPerformers$findPerformers(
      performers: (l$performers as List<dynamic>)
          .map(
            (e) => Fragment$PerformerEdit.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Fragment$PerformerEdit> performers;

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
    if (other is! Query$BulkEditPerformers$findPerformers ||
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

extension UtilityExtension$Query$BulkEditPerformers$findPerformers
    on Query$BulkEditPerformers$findPerformers {
  CopyWith$Query$BulkEditPerformers$findPerformers<
    Query$BulkEditPerformers$findPerformers
  >
  get copyWith =>
      CopyWith$Query$BulkEditPerformers$findPerformers(this, (i) => i);
}

abstract class CopyWith$Query$BulkEditPerformers$findPerformers<TRes> {
  factory CopyWith$Query$BulkEditPerformers$findPerformers(
    Query$BulkEditPerformers$findPerformers instance,
    TRes Function(Query$BulkEditPerformers$findPerformers) then,
  ) = _CopyWithImpl$Query$BulkEditPerformers$findPerformers;

  factory CopyWith$Query$BulkEditPerformers$findPerformers.stub(TRes res) =
      _CopyWithStubImpl$Query$BulkEditPerformers$findPerformers;

  TRes call({List<Fragment$PerformerEdit>? performers, String? $__typename});
  TRes performers(
    Iterable<Fragment$PerformerEdit> Function(
      Iterable<CopyWith$Fragment$PerformerEdit<Fragment$PerformerEdit>>,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$BulkEditPerformers$findPerformers<TRes>
    implements CopyWith$Query$BulkEditPerformers$findPerformers<TRes> {
  _CopyWithImpl$Query$BulkEditPerformers$findPerformers(
    this._instance,
    this._then,
  );

  final Query$BulkEditPerformers$findPerformers _instance;

  final TRes Function(Query$BulkEditPerformers$findPerformers) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? performers = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$BulkEditPerformers$findPerformers(
      performers: performers == _undefined || performers == null
          ? _instance.performers
          : (performers as List<Fragment$PerformerEdit>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes performers(
    Iterable<Fragment$PerformerEdit> Function(
      Iterable<CopyWith$Fragment$PerformerEdit<Fragment$PerformerEdit>>,
    )
    _fn,
  ) => call(
    performers: _fn(
      _instance.performers.map(
        (e) => CopyWith$Fragment$PerformerEdit(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$BulkEditPerformers$findPerformers<TRes>
    implements CopyWith$Query$BulkEditPerformers$findPerformers<TRes> {
  _CopyWithStubImpl$Query$BulkEditPerformers$findPerformers(this._res);

  TRes _res;

  call({List<Fragment$PerformerEdit>? performers, String? $__typename}) => _res;

  performers(_fn) => _res;
}

class Variables$Query$BulkEditStudios {
  factory Variables$Query$BulkEditStudios({
    Input$FindFilterType? filter,
    List<String>? ids,
  }) => Variables$Query$BulkEditStudios._({
    if (filter != null) r'filter': filter,
    if (ids != null) r'ids': ids,
  });

  Variables$Query$BulkEditStudios._(this._$data);

  factory Variables$Query$BulkEditStudios.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('filter')) {
      final l$filter = data['filter'];
      result$data['filter'] = l$filter == null
          ? null
          : Input$FindFilterType.fromJson((l$filter as Map<String, dynamic>));
    }
    if (data.containsKey('ids')) {
      final l$ids = data['ids'];
      result$data['ids'] = (l$ids as List<dynamic>?)
          ?.map((e) => (e as String))
          .toList();
    }
    return Variables$Query$BulkEditStudios._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$FindFilterType? get filter =>
      (_$data['filter'] as Input$FindFilterType?);

  List<String>? get ids => (_$data['ids'] as List<String>?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('filter')) {
      final l$filter = filter;
      result$data['filter'] = l$filter?.toJson();
    }
    if (_$data.containsKey('ids')) {
      final l$ids = ids;
      result$data['ids'] = l$ids?.map((e) => e).toList();
    }
    return result$data;
  }

  CopyWith$Variables$Query$BulkEditStudios<Variables$Query$BulkEditStudios>
  get copyWith => CopyWith$Variables$Query$BulkEditStudios(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$BulkEditStudios ||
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
    final l$ids = ids;
    return Object.hashAll([
      _$data.containsKey('filter') ? l$filter : const {},
      _$data.containsKey('ids')
          ? l$ids == null
                ? null
                : Object.hashAll(l$ids.map((v) => v))
          : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$BulkEditStudios<TRes> {
  factory CopyWith$Variables$Query$BulkEditStudios(
    Variables$Query$BulkEditStudios instance,
    TRes Function(Variables$Query$BulkEditStudios) then,
  ) = _CopyWithImpl$Variables$Query$BulkEditStudios;

  factory CopyWith$Variables$Query$BulkEditStudios.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$BulkEditStudios;

  TRes call({Input$FindFilterType? filter, List<String>? ids});
}

class _CopyWithImpl$Variables$Query$BulkEditStudios<TRes>
    implements CopyWith$Variables$Query$BulkEditStudios<TRes> {
  _CopyWithImpl$Variables$Query$BulkEditStudios(this._instance, this._then);

  final Variables$Query$BulkEditStudios _instance;

  final TRes Function(Variables$Query$BulkEditStudios) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? filter = _undefined, Object? ids = _undefined}) => _then(
    Variables$Query$BulkEditStudios._({
      ..._instance._$data,
      if (filter != _undefined) 'filter': (filter as Input$FindFilterType?),
      if (ids != _undefined) 'ids': (ids as List<String>?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$BulkEditStudios<TRes>
    implements CopyWith$Variables$Query$BulkEditStudios<TRes> {
  _CopyWithStubImpl$Variables$Query$BulkEditStudios(this._res);

  TRes _res;

  call({Input$FindFilterType? filter, List<String>? ids}) => _res;
}

class Query$BulkEditStudios {
  Query$BulkEditStudios({
    required this.findStudios,
    this.$__typename = 'Query',
  });

  factory Query$BulkEditStudios.fromJson(Map<String, dynamic> json) {
    final l$findStudios = json['findStudios'];
    final l$$__typename = json['__typename'];
    return Query$BulkEditStudios(
      findStudios: Query$BulkEditStudios$findStudios.fromJson(
        (l$findStudios as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$BulkEditStudios$findStudios findStudios;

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
    if (other is! Query$BulkEditStudios || runtimeType != other.runtimeType) {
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

extension UtilityExtension$Query$BulkEditStudios on Query$BulkEditStudios {
  CopyWith$Query$BulkEditStudios<Query$BulkEditStudios> get copyWith =>
      CopyWith$Query$BulkEditStudios(this, (i) => i);
}

abstract class CopyWith$Query$BulkEditStudios<TRes> {
  factory CopyWith$Query$BulkEditStudios(
    Query$BulkEditStudios instance,
    TRes Function(Query$BulkEditStudios) then,
  ) = _CopyWithImpl$Query$BulkEditStudios;

  factory CopyWith$Query$BulkEditStudios.stub(TRes res) =
      _CopyWithStubImpl$Query$BulkEditStudios;

  TRes call({
    Query$BulkEditStudios$findStudios? findStudios,
    String? $__typename,
  });
  CopyWith$Query$BulkEditStudios$findStudios<TRes> get findStudios;
}

class _CopyWithImpl$Query$BulkEditStudios<TRes>
    implements CopyWith$Query$BulkEditStudios<TRes> {
  _CopyWithImpl$Query$BulkEditStudios(this._instance, this._then);

  final Query$BulkEditStudios _instance;

  final TRes Function(Query$BulkEditStudios) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findStudios = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$BulkEditStudios(
      findStudios: findStudios == _undefined || findStudios == null
          ? _instance.findStudios
          : (findStudios as Query$BulkEditStudios$findStudios),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$BulkEditStudios$findStudios<TRes> get findStudios {
    final local$findStudios = _instance.findStudios;
    return CopyWith$Query$BulkEditStudios$findStudios(
      local$findStudios,
      (e) => call(findStudios: e),
    );
  }
}

class _CopyWithStubImpl$Query$BulkEditStudios<TRes>
    implements CopyWith$Query$BulkEditStudios<TRes> {
  _CopyWithStubImpl$Query$BulkEditStudios(this._res);

  TRes _res;

  call({Query$BulkEditStudios$findStudios? findStudios, String? $__typename}) =>
      _res;

  CopyWith$Query$BulkEditStudios$findStudios<TRes> get findStudios =>
      CopyWith$Query$BulkEditStudios$findStudios.stub(_res);
}

const documentNodeQueryBulkEditStudios = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'BulkEditStudios'),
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
            name: NameNode(value: 'findStudios'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: VariableNode(name: NameNode(value: 'filter')),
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
                  name: NameNode(value: 'studios'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FragmentSpreadNode(
                        name: NameNode(value: 'StudioEdit'),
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
    fragmentDefinitionStudioEdit,
    fragmentDefinitionEditStashId,
  ],
);
Query$BulkEditStudios _parserFn$Query$BulkEditStudios(
  Map<String, dynamic> data,
) => Query$BulkEditStudios.fromJson(data);
typedef OnQueryComplete$Query$BulkEditStudios = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$BulkEditStudios?,
);

class Options$Query$BulkEditStudios
    extends graphql.QueryOptions<Query$BulkEditStudios> {
  Options$Query$BulkEditStudios({
    String? operationName,
    Variables$Query$BulkEditStudios? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$BulkEditStudios? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$BulkEditStudios? onComplete,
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
                 data == null ? null : _parserFn$Query$BulkEditStudios(data),
               ),
         onError: onError,
         document: documentNodeQueryBulkEditStudios,
         parserFn: _parserFn$Query$BulkEditStudios,
       );

  final OnQueryComplete$Query$BulkEditStudios? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$BulkEditStudios
    extends graphql.WatchQueryOptions<Query$BulkEditStudios> {
  WatchOptions$Query$BulkEditStudios({
    String? operationName,
    Variables$Query$BulkEditStudios? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$BulkEditStudios? typedOptimisticResult,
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
         document: documentNodeQueryBulkEditStudios,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$BulkEditStudios,
       );
}

class FetchMoreOptions$Query$BulkEditStudios extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$BulkEditStudios({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$BulkEditStudios? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryBulkEditStudios,
       );
}

extension ClientExtension$Query$BulkEditStudios on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$BulkEditStudios>> query$BulkEditStudios([
    Options$Query$BulkEditStudios? options,
  ]) async => await this.query(options ?? Options$Query$BulkEditStudios());

  graphql.ObservableQuery<Query$BulkEditStudios> watchQuery$BulkEditStudios([
    WatchOptions$Query$BulkEditStudios? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$BulkEditStudios());

  void writeQuery$BulkEditStudios({
    required Query$BulkEditStudios data,
    Variables$Query$BulkEditStudios? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryBulkEditStudios),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$BulkEditStudios? readQuery$BulkEditStudios({
    Variables$Query$BulkEditStudios? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryBulkEditStudios,
        ),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$BulkEditStudios.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$BulkEditStudios>
useQuery$BulkEditStudios([Options$Query$BulkEditStudios? options]) =>
    graphql_flutter.useQuery(options ?? Options$Query$BulkEditStudios());
graphql.ObservableQuery<Query$BulkEditStudios> useWatchQuery$BulkEditStudios([
  WatchOptions$Query$BulkEditStudios? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$BulkEditStudios(),
);

class Query$BulkEditStudios$Widget
    extends graphql_flutter.Query<Query$BulkEditStudios> {
  Query$BulkEditStudios$Widget({
    widgets.Key? key,
    Options$Query$BulkEditStudios? options,
    required graphql_flutter.QueryBuilder<Query$BulkEditStudios> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$BulkEditStudios(),
         builder: builder,
       );
}

class Query$BulkEditStudios$findStudios {
  Query$BulkEditStudios$findStudios({
    required this.studios,
    this.$__typename = 'FindStudiosResultType',
  });

  factory Query$BulkEditStudios$findStudios.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$studios = json['studios'];
    final l$$__typename = json['__typename'];
    return Query$BulkEditStudios$findStudios(
      studios: (l$studios as List<dynamic>)
          .map((e) => Fragment$StudioEdit.fromJson((e as Map<String, dynamic>)))
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Fragment$StudioEdit> studios;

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
    if (other is! Query$BulkEditStudios$findStudios ||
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

extension UtilityExtension$Query$BulkEditStudios$findStudios
    on Query$BulkEditStudios$findStudios {
  CopyWith$Query$BulkEditStudios$findStudios<Query$BulkEditStudios$findStudios>
  get copyWith => CopyWith$Query$BulkEditStudios$findStudios(this, (i) => i);
}

abstract class CopyWith$Query$BulkEditStudios$findStudios<TRes> {
  factory CopyWith$Query$BulkEditStudios$findStudios(
    Query$BulkEditStudios$findStudios instance,
    TRes Function(Query$BulkEditStudios$findStudios) then,
  ) = _CopyWithImpl$Query$BulkEditStudios$findStudios;

  factory CopyWith$Query$BulkEditStudios$findStudios.stub(TRes res) =
      _CopyWithStubImpl$Query$BulkEditStudios$findStudios;

  TRes call({List<Fragment$StudioEdit>? studios, String? $__typename});
  TRes studios(
    Iterable<Fragment$StudioEdit> Function(
      Iterable<CopyWith$Fragment$StudioEdit<Fragment$StudioEdit>>,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$BulkEditStudios$findStudios<TRes>
    implements CopyWith$Query$BulkEditStudios$findStudios<TRes> {
  _CopyWithImpl$Query$BulkEditStudios$findStudios(this._instance, this._then);

  final Query$BulkEditStudios$findStudios _instance;

  final TRes Function(Query$BulkEditStudios$findStudios) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? studios = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$BulkEditStudios$findStudios(
          studios: studios == _undefined || studios == null
              ? _instance.studios
              : (studios as List<Fragment$StudioEdit>),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );

  TRes studios(
    Iterable<Fragment$StudioEdit> Function(
      Iterable<CopyWith$Fragment$StudioEdit<Fragment$StudioEdit>>,
    )
    _fn,
  ) => call(
    studios: _fn(
      _instance.studios.map((e) => CopyWith$Fragment$StudioEdit(e, (i) => i)),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$BulkEditStudios$findStudios<TRes>
    implements CopyWith$Query$BulkEditStudios$findStudios<TRes> {
  _CopyWithStubImpl$Query$BulkEditStudios$findStudios(this._res);

  TRes _res;

  call({List<Fragment$StudioEdit>? studios, String? $__typename}) => _res;

  studios(_fn) => _res;
}

class Variables$Query$BulkEditTags {
  factory Variables$Query$BulkEditTags({
    Input$FindFilterType? filter,
    List<String>? ids,
  }) => Variables$Query$BulkEditTags._({
    if (filter != null) r'filter': filter,
    if (ids != null) r'ids': ids,
  });

  Variables$Query$BulkEditTags._(this._$data);

  factory Variables$Query$BulkEditTags.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('filter')) {
      final l$filter = data['filter'];
      result$data['filter'] = l$filter == null
          ? null
          : Input$FindFilterType.fromJson((l$filter as Map<String, dynamic>));
    }
    if (data.containsKey('ids')) {
      final l$ids = data['ids'];
      result$data['ids'] = (l$ids as List<dynamic>?)
          ?.map((e) => (e as String))
          .toList();
    }
    return Variables$Query$BulkEditTags._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$FindFilterType? get filter =>
      (_$data['filter'] as Input$FindFilterType?);

  List<String>? get ids => (_$data['ids'] as List<String>?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('filter')) {
      final l$filter = filter;
      result$data['filter'] = l$filter?.toJson();
    }
    if (_$data.containsKey('ids')) {
      final l$ids = ids;
      result$data['ids'] = l$ids?.map((e) => e).toList();
    }
    return result$data;
  }

  CopyWith$Variables$Query$BulkEditTags<Variables$Query$BulkEditTags>
  get copyWith => CopyWith$Variables$Query$BulkEditTags(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$BulkEditTags ||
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
    final l$ids = ids;
    return Object.hashAll([
      _$data.containsKey('filter') ? l$filter : const {},
      _$data.containsKey('ids')
          ? l$ids == null
                ? null
                : Object.hashAll(l$ids.map((v) => v))
          : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$BulkEditTags<TRes> {
  factory CopyWith$Variables$Query$BulkEditTags(
    Variables$Query$BulkEditTags instance,
    TRes Function(Variables$Query$BulkEditTags) then,
  ) = _CopyWithImpl$Variables$Query$BulkEditTags;

  factory CopyWith$Variables$Query$BulkEditTags.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$BulkEditTags;

  TRes call({Input$FindFilterType? filter, List<String>? ids});
}

class _CopyWithImpl$Variables$Query$BulkEditTags<TRes>
    implements CopyWith$Variables$Query$BulkEditTags<TRes> {
  _CopyWithImpl$Variables$Query$BulkEditTags(this._instance, this._then);

  final Variables$Query$BulkEditTags _instance;

  final TRes Function(Variables$Query$BulkEditTags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? filter = _undefined, Object? ids = _undefined}) => _then(
    Variables$Query$BulkEditTags._({
      ..._instance._$data,
      if (filter != _undefined) 'filter': (filter as Input$FindFilterType?),
      if (ids != _undefined) 'ids': (ids as List<String>?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$BulkEditTags<TRes>
    implements CopyWith$Variables$Query$BulkEditTags<TRes> {
  _CopyWithStubImpl$Variables$Query$BulkEditTags(this._res);

  TRes _res;

  call({Input$FindFilterType? filter, List<String>? ids}) => _res;
}

class Query$BulkEditTags {
  Query$BulkEditTags({required this.findTags, this.$__typename = 'Query'});

  factory Query$BulkEditTags.fromJson(Map<String, dynamic> json) {
    final l$findTags = json['findTags'];
    final l$$__typename = json['__typename'];
    return Query$BulkEditTags(
      findTags: Query$BulkEditTags$findTags.fromJson(
        (l$findTags as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$BulkEditTags$findTags findTags;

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
    if (other is! Query$BulkEditTags || runtimeType != other.runtimeType) {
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

extension UtilityExtension$Query$BulkEditTags on Query$BulkEditTags {
  CopyWith$Query$BulkEditTags<Query$BulkEditTags> get copyWith =>
      CopyWith$Query$BulkEditTags(this, (i) => i);
}

abstract class CopyWith$Query$BulkEditTags<TRes> {
  factory CopyWith$Query$BulkEditTags(
    Query$BulkEditTags instance,
    TRes Function(Query$BulkEditTags) then,
  ) = _CopyWithImpl$Query$BulkEditTags;

  factory CopyWith$Query$BulkEditTags.stub(TRes res) =
      _CopyWithStubImpl$Query$BulkEditTags;

  TRes call({Query$BulkEditTags$findTags? findTags, String? $__typename});
  CopyWith$Query$BulkEditTags$findTags<TRes> get findTags;
}

class _CopyWithImpl$Query$BulkEditTags<TRes>
    implements CopyWith$Query$BulkEditTags<TRes> {
  _CopyWithImpl$Query$BulkEditTags(this._instance, this._then);

  final Query$BulkEditTags _instance;

  final TRes Function(Query$BulkEditTags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findTags = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$BulkEditTags(
      findTags: findTags == _undefined || findTags == null
          ? _instance.findTags
          : (findTags as Query$BulkEditTags$findTags),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$BulkEditTags$findTags<TRes> get findTags {
    final local$findTags = _instance.findTags;
    return CopyWith$Query$BulkEditTags$findTags(
      local$findTags,
      (e) => call(findTags: e),
    );
  }
}

class _CopyWithStubImpl$Query$BulkEditTags<TRes>
    implements CopyWith$Query$BulkEditTags<TRes> {
  _CopyWithStubImpl$Query$BulkEditTags(this._res);

  TRes _res;

  call({Query$BulkEditTags$findTags? findTags, String? $__typename}) => _res;

  CopyWith$Query$BulkEditTags$findTags<TRes> get findTags =>
      CopyWith$Query$BulkEditTags$findTags.stub(_res);
}

const documentNodeQueryBulkEditTags = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'BulkEditTags'),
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
            name: NameNode(value: 'findTags'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: VariableNode(name: NameNode(value: 'filter')),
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
                  name: NameNode(value: 'tags'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FragmentSpreadNode(
                        name: NameNode(value: 'TagEdit'),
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
    fragmentDefinitionTagEdit,
    fragmentDefinitionEditStashId,
  ],
);
Query$BulkEditTags _parserFn$Query$BulkEditTags(Map<String, dynamic> data) =>
    Query$BulkEditTags.fromJson(data);
typedef OnQueryComplete$Query$BulkEditTags = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$BulkEditTags?,
);

class Options$Query$BulkEditTags
    extends graphql.QueryOptions<Query$BulkEditTags> {
  Options$Query$BulkEditTags({
    String? operationName,
    Variables$Query$BulkEditTags? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$BulkEditTags? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$BulkEditTags? onComplete,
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
                 data == null ? null : _parserFn$Query$BulkEditTags(data),
               ),
         onError: onError,
         document: documentNodeQueryBulkEditTags,
         parserFn: _parserFn$Query$BulkEditTags,
       );

  final OnQueryComplete$Query$BulkEditTags? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$BulkEditTags
    extends graphql.WatchQueryOptions<Query$BulkEditTags> {
  WatchOptions$Query$BulkEditTags({
    String? operationName,
    Variables$Query$BulkEditTags? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$BulkEditTags? typedOptimisticResult,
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
         document: documentNodeQueryBulkEditTags,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$BulkEditTags,
       );
}

class FetchMoreOptions$Query$BulkEditTags extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$BulkEditTags({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$BulkEditTags? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryBulkEditTags,
       );
}

extension ClientExtension$Query$BulkEditTags on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$BulkEditTags>> query$BulkEditTags([
    Options$Query$BulkEditTags? options,
  ]) async => await this.query(options ?? Options$Query$BulkEditTags());

  graphql.ObservableQuery<Query$BulkEditTags> watchQuery$BulkEditTags([
    WatchOptions$Query$BulkEditTags? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$BulkEditTags());

  void writeQuery$BulkEditTags({
    required Query$BulkEditTags data,
    Variables$Query$BulkEditTags? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryBulkEditTags),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$BulkEditTags? readQuery$BulkEditTags({
    Variables$Query$BulkEditTags? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryBulkEditTags),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$BulkEditTags.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$BulkEditTags> useQuery$BulkEditTags([
  Options$Query$BulkEditTags? options,
]) => graphql_flutter.useQuery(options ?? Options$Query$BulkEditTags());
graphql.ObservableQuery<Query$BulkEditTags> useWatchQuery$BulkEditTags([
  WatchOptions$Query$BulkEditTags? options,
]) =>
    graphql_flutter.useWatchQuery(options ?? WatchOptions$Query$BulkEditTags());

class Query$BulkEditTags$Widget
    extends graphql_flutter.Query<Query$BulkEditTags> {
  Query$BulkEditTags$Widget({
    widgets.Key? key,
    Options$Query$BulkEditTags? options,
    required graphql_flutter.QueryBuilder<Query$BulkEditTags> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$BulkEditTags(),
         builder: builder,
       );
}

class Query$BulkEditTags$findTags {
  Query$BulkEditTags$findTags({
    required this.tags,
    this.$__typename = 'FindTagsResultType',
  });

  factory Query$BulkEditTags$findTags.fromJson(Map<String, dynamic> json) {
    final l$tags = json['tags'];
    final l$$__typename = json['__typename'];
    return Query$BulkEditTags$findTags(
      tags: (l$tags as List<dynamic>)
          .map((e) => Fragment$TagEdit.fromJson((e as Map<String, dynamic>)))
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Fragment$TagEdit> tags;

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
    if (other is! Query$BulkEditTags$findTags ||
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

extension UtilityExtension$Query$BulkEditTags$findTags
    on Query$BulkEditTags$findTags {
  CopyWith$Query$BulkEditTags$findTags<Query$BulkEditTags$findTags>
  get copyWith => CopyWith$Query$BulkEditTags$findTags(this, (i) => i);
}

abstract class CopyWith$Query$BulkEditTags$findTags<TRes> {
  factory CopyWith$Query$BulkEditTags$findTags(
    Query$BulkEditTags$findTags instance,
    TRes Function(Query$BulkEditTags$findTags) then,
  ) = _CopyWithImpl$Query$BulkEditTags$findTags;

  factory CopyWith$Query$BulkEditTags$findTags.stub(TRes res) =
      _CopyWithStubImpl$Query$BulkEditTags$findTags;

  TRes call({List<Fragment$TagEdit>? tags, String? $__typename});
  TRes tags(
    Iterable<Fragment$TagEdit> Function(
      Iterable<CopyWith$Fragment$TagEdit<Fragment$TagEdit>>,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$BulkEditTags$findTags<TRes>
    implements CopyWith$Query$BulkEditTags$findTags<TRes> {
  _CopyWithImpl$Query$BulkEditTags$findTags(this._instance, this._then);

  final Query$BulkEditTags$findTags _instance;

  final TRes Function(Query$BulkEditTags$findTags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? tags = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$BulkEditTags$findTags(
          tags: tags == _undefined || tags == null
              ? _instance.tags
              : (tags as List<Fragment$TagEdit>),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );

  TRes tags(
    Iterable<Fragment$TagEdit> Function(
      Iterable<CopyWith$Fragment$TagEdit<Fragment$TagEdit>>,
    )
    _fn,
  ) => call(
    tags: _fn(_instance.tags.map((e) => CopyWith$Fragment$TagEdit(e, (i) => i)))
        .toList(),
  );
}

class _CopyWithStubImpl$Query$BulkEditTags$findTags<TRes>
    implements CopyWith$Query$BulkEditTags$findTags<TRes> {
  _CopyWithStubImpl$Query$BulkEditTags$findTags(this._res);

  TRes _res;

  call({List<Fragment$TagEdit>? tags, String? $__typename}) => _res;

  tags(_fn) => _res;
}

class Variables$Query$BulkEditGroups {
  factory Variables$Query$BulkEditGroups({
    Input$FindFilterType? filter,
    List<String>? ids,
  }) => Variables$Query$BulkEditGroups._({
    if (filter != null) r'filter': filter,
    if (ids != null) r'ids': ids,
  });

  Variables$Query$BulkEditGroups._(this._$data);

  factory Variables$Query$BulkEditGroups.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('filter')) {
      final l$filter = data['filter'];
      result$data['filter'] = l$filter == null
          ? null
          : Input$FindFilterType.fromJson((l$filter as Map<String, dynamic>));
    }
    if (data.containsKey('ids')) {
      final l$ids = data['ids'];
      result$data['ids'] = (l$ids as List<dynamic>?)
          ?.map((e) => (e as String))
          .toList();
    }
    return Variables$Query$BulkEditGroups._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$FindFilterType? get filter =>
      (_$data['filter'] as Input$FindFilterType?);

  List<String>? get ids => (_$data['ids'] as List<String>?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('filter')) {
      final l$filter = filter;
      result$data['filter'] = l$filter?.toJson();
    }
    if (_$data.containsKey('ids')) {
      final l$ids = ids;
      result$data['ids'] = l$ids?.map((e) => e).toList();
    }
    return result$data;
  }

  CopyWith$Variables$Query$BulkEditGroups<Variables$Query$BulkEditGroups>
  get copyWith => CopyWith$Variables$Query$BulkEditGroups(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$BulkEditGroups ||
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
    final l$ids = ids;
    return Object.hashAll([
      _$data.containsKey('filter') ? l$filter : const {},
      _$data.containsKey('ids')
          ? l$ids == null
                ? null
                : Object.hashAll(l$ids.map((v) => v))
          : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$BulkEditGroups<TRes> {
  factory CopyWith$Variables$Query$BulkEditGroups(
    Variables$Query$BulkEditGroups instance,
    TRes Function(Variables$Query$BulkEditGroups) then,
  ) = _CopyWithImpl$Variables$Query$BulkEditGroups;

  factory CopyWith$Variables$Query$BulkEditGroups.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$BulkEditGroups;

  TRes call({Input$FindFilterType? filter, List<String>? ids});
}

class _CopyWithImpl$Variables$Query$BulkEditGroups<TRes>
    implements CopyWith$Variables$Query$BulkEditGroups<TRes> {
  _CopyWithImpl$Variables$Query$BulkEditGroups(this._instance, this._then);

  final Variables$Query$BulkEditGroups _instance;

  final TRes Function(Variables$Query$BulkEditGroups) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? filter = _undefined, Object? ids = _undefined}) => _then(
    Variables$Query$BulkEditGroups._({
      ..._instance._$data,
      if (filter != _undefined) 'filter': (filter as Input$FindFilterType?),
      if (ids != _undefined) 'ids': (ids as List<String>?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$BulkEditGroups<TRes>
    implements CopyWith$Variables$Query$BulkEditGroups<TRes> {
  _CopyWithStubImpl$Variables$Query$BulkEditGroups(this._res);

  TRes _res;

  call({Input$FindFilterType? filter, List<String>? ids}) => _res;
}

class Query$BulkEditGroups {
  Query$BulkEditGroups({required this.findGroups, this.$__typename = 'Query'});

  factory Query$BulkEditGroups.fromJson(Map<String, dynamic> json) {
    final l$findGroups = json['findGroups'];
    final l$$__typename = json['__typename'];
    return Query$BulkEditGroups(
      findGroups: Query$BulkEditGroups$findGroups.fromJson(
        (l$findGroups as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$BulkEditGroups$findGroups findGroups;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findGroups = findGroups;
    _resultData['findGroups'] = l$findGroups.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findGroups = findGroups;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findGroups, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$BulkEditGroups || runtimeType != other.runtimeType) {
      return false;
    }
    final l$findGroups = findGroups;
    final lOther$findGroups = other.findGroups;
    if (l$findGroups != lOther$findGroups) {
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

extension UtilityExtension$Query$BulkEditGroups on Query$BulkEditGroups {
  CopyWith$Query$BulkEditGroups<Query$BulkEditGroups> get copyWith =>
      CopyWith$Query$BulkEditGroups(this, (i) => i);
}

abstract class CopyWith$Query$BulkEditGroups<TRes> {
  factory CopyWith$Query$BulkEditGroups(
    Query$BulkEditGroups instance,
    TRes Function(Query$BulkEditGroups) then,
  ) = _CopyWithImpl$Query$BulkEditGroups;

  factory CopyWith$Query$BulkEditGroups.stub(TRes res) =
      _CopyWithStubImpl$Query$BulkEditGroups;

  TRes call({Query$BulkEditGroups$findGroups? findGroups, String? $__typename});
  CopyWith$Query$BulkEditGroups$findGroups<TRes> get findGroups;
}

class _CopyWithImpl$Query$BulkEditGroups<TRes>
    implements CopyWith$Query$BulkEditGroups<TRes> {
  _CopyWithImpl$Query$BulkEditGroups(this._instance, this._then);

  final Query$BulkEditGroups _instance;

  final TRes Function(Query$BulkEditGroups) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findGroups = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$BulkEditGroups(
      findGroups: findGroups == _undefined || findGroups == null
          ? _instance.findGroups
          : (findGroups as Query$BulkEditGroups$findGroups),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$BulkEditGroups$findGroups<TRes> get findGroups {
    final local$findGroups = _instance.findGroups;
    return CopyWith$Query$BulkEditGroups$findGroups(
      local$findGroups,
      (e) => call(findGroups: e),
    );
  }
}

class _CopyWithStubImpl$Query$BulkEditGroups<TRes>
    implements CopyWith$Query$BulkEditGroups<TRes> {
  _CopyWithStubImpl$Query$BulkEditGroups(this._res);

  TRes _res;

  call({Query$BulkEditGroups$findGroups? findGroups, String? $__typename}) =>
      _res;

  CopyWith$Query$BulkEditGroups$findGroups<TRes> get findGroups =>
      CopyWith$Query$BulkEditGroups$findGroups.stub(_res);
}

const documentNodeQueryBulkEditGroups = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'BulkEditGroups'),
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
            name: NameNode(value: 'findGroups'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: VariableNode(name: NameNode(value: 'filter')),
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
                  name: NameNode(value: 'groups'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FragmentSpreadNode(
                        name: NameNode(value: 'GroupEdit'),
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
    fragmentDefinitionGroupEdit,
  ],
);
Query$BulkEditGroups _parserFn$Query$BulkEditGroups(
  Map<String, dynamic> data,
) => Query$BulkEditGroups.fromJson(data);
typedef OnQueryComplete$Query$BulkEditGroups = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$BulkEditGroups?,
);

class Options$Query$BulkEditGroups
    extends graphql.QueryOptions<Query$BulkEditGroups> {
  Options$Query$BulkEditGroups({
    String? operationName,
    Variables$Query$BulkEditGroups? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$BulkEditGroups? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$BulkEditGroups? onComplete,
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
                 data == null ? null : _parserFn$Query$BulkEditGroups(data),
               ),
         onError: onError,
         document: documentNodeQueryBulkEditGroups,
         parserFn: _parserFn$Query$BulkEditGroups,
       );

  final OnQueryComplete$Query$BulkEditGroups? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$BulkEditGroups
    extends graphql.WatchQueryOptions<Query$BulkEditGroups> {
  WatchOptions$Query$BulkEditGroups({
    String? operationName,
    Variables$Query$BulkEditGroups? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$BulkEditGroups? typedOptimisticResult,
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
         document: documentNodeQueryBulkEditGroups,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$BulkEditGroups,
       );
}

class FetchMoreOptions$Query$BulkEditGroups extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$BulkEditGroups({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$BulkEditGroups? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryBulkEditGroups,
       );
}

extension ClientExtension$Query$BulkEditGroups on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$BulkEditGroups>> query$BulkEditGroups([
    Options$Query$BulkEditGroups? options,
  ]) async => await this.query(options ?? Options$Query$BulkEditGroups());

  graphql.ObservableQuery<Query$BulkEditGroups> watchQuery$BulkEditGroups([
    WatchOptions$Query$BulkEditGroups? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$BulkEditGroups());

  void writeQuery$BulkEditGroups({
    required Query$BulkEditGroups data,
    Variables$Query$BulkEditGroups? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryBulkEditGroups),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$BulkEditGroups? readQuery$BulkEditGroups({
    Variables$Query$BulkEditGroups? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryBulkEditGroups),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$BulkEditGroups.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$BulkEditGroups> useQuery$BulkEditGroups([
  Options$Query$BulkEditGroups? options,
]) => graphql_flutter.useQuery(options ?? Options$Query$BulkEditGroups());
graphql.ObservableQuery<Query$BulkEditGroups> useWatchQuery$BulkEditGroups([
  WatchOptions$Query$BulkEditGroups? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$BulkEditGroups(),
);

class Query$BulkEditGroups$Widget
    extends graphql_flutter.Query<Query$BulkEditGroups> {
  Query$BulkEditGroups$Widget({
    widgets.Key? key,
    Options$Query$BulkEditGroups? options,
    required graphql_flutter.QueryBuilder<Query$BulkEditGroups> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$BulkEditGroups(),
         builder: builder,
       );
}

class Query$BulkEditGroups$findGroups {
  Query$BulkEditGroups$findGroups({
    required this.groups,
    this.$__typename = 'FindGroupsResultType',
  });

  factory Query$BulkEditGroups$findGroups.fromJson(Map<String, dynamic> json) {
    final l$groups = json['groups'];
    final l$$__typename = json['__typename'];
    return Query$BulkEditGroups$findGroups(
      groups: (l$groups as List<dynamic>)
          .map((e) => Fragment$GroupEdit.fromJson((e as Map<String, dynamic>)))
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Fragment$GroupEdit> groups;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$groups = groups;
    _resultData['groups'] = l$groups.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$groups = groups;
    final l$$__typename = $__typename;
    return Object.hashAll([
      Object.hashAll(l$groups.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$BulkEditGroups$findGroups ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$groups = groups;
    final lOther$groups = other.groups;
    if (l$groups.length != lOther$groups.length) {
      return false;
    }
    for (int i = 0; i < l$groups.length; i++) {
      final l$groups$entry = l$groups[i];
      final lOther$groups$entry = lOther$groups[i];
      if (l$groups$entry != lOther$groups$entry) {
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

extension UtilityExtension$Query$BulkEditGroups$findGroups
    on Query$BulkEditGroups$findGroups {
  CopyWith$Query$BulkEditGroups$findGroups<Query$BulkEditGroups$findGroups>
  get copyWith => CopyWith$Query$BulkEditGroups$findGroups(this, (i) => i);
}

abstract class CopyWith$Query$BulkEditGroups$findGroups<TRes> {
  factory CopyWith$Query$BulkEditGroups$findGroups(
    Query$BulkEditGroups$findGroups instance,
    TRes Function(Query$BulkEditGroups$findGroups) then,
  ) = _CopyWithImpl$Query$BulkEditGroups$findGroups;

  factory CopyWith$Query$BulkEditGroups$findGroups.stub(TRes res) =
      _CopyWithStubImpl$Query$BulkEditGroups$findGroups;

  TRes call({List<Fragment$GroupEdit>? groups, String? $__typename});
  TRes groups(
    Iterable<Fragment$GroupEdit> Function(
      Iterable<CopyWith$Fragment$GroupEdit<Fragment$GroupEdit>>,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$BulkEditGroups$findGroups<TRes>
    implements CopyWith$Query$BulkEditGroups$findGroups<TRes> {
  _CopyWithImpl$Query$BulkEditGroups$findGroups(this._instance, this._then);

  final Query$BulkEditGroups$findGroups _instance;

  final TRes Function(Query$BulkEditGroups$findGroups) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? groups = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$BulkEditGroups$findGroups(
          groups: groups == _undefined || groups == null
              ? _instance.groups
              : (groups as List<Fragment$GroupEdit>),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );

  TRes groups(
    Iterable<Fragment$GroupEdit> Function(
      Iterable<CopyWith$Fragment$GroupEdit<Fragment$GroupEdit>>,
    )
    _fn,
  ) => call(
    groups: _fn(
      _instance.groups.map((e) => CopyWith$Fragment$GroupEdit(e, (i) => i)),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$BulkEditGroups$findGroups<TRes>
    implements CopyWith$Query$BulkEditGroups$findGroups<TRes> {
  _CopyWithStubImpl$Query$BulkEditGroups$findGroups(this._res);

  TRes _res;

  call({List<Fragment$GroupEdit>? groups, String? $__typename}) => _res;

  groups(_fn) => _res;
}

class Variables$Mutation$BulkUpdateScenes {
  factory Variables$Mutation$BulkUpdateScenes({
    required Input$BulkSceneUpdateInput input,
  }) => Variables$Mutation$BulkUpdateScenes._({r'input': input});

  Variables$Mutation$BulkUpdateScenes._(this._$data);

  factory Variables$Mutation$BulkUpdateScenes.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$BulkSceneUpdateInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$BulkUpdateScenes._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$BulkSceneUpdateInput get input =>
      (_$data['input'] as Input$BulkSceneUpdateInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$BulkUpdateScenes<
    Variables$Mutation$BulkUpdateScenes
  >
  get copyWith => CopyWith$Variables$Mutation$BulkUpdateScenes(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$BulkUpdateScenes ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$input = input;
    final lOther$input = other.input;
    if (l$input != lOther$input) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$input = input;
    return Object.hashAll([l$input]);
  }
}

abstract class CopyWith$Variables$Mutation$BulkUpdateScenes<TRes> {
  factory CopyWith$Variables$Mutation$BulkUpdateScenes(
    Variables$Mutation$BulkUpdateScenes instance,
    TRes Function(Variables$Mutation$BulkUpdateScenes) then,
  ) = _CopyWithImpl$Variables$Mutation$BulkUpdateScenes;

  factory CopyWith$Variables$Mutation$BulkUpdateScenes.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$BulkUpdateScenes;

  TRes call({Input$BulkSceneUpdateInput? input});
}

class _CopyWithImpl$Variables$Mutation$BulkUpdateScenes<TRes>
    implements CopyWith$Variables$Mutation$BulkUpdateScenes<TRes> {
  _CopyWithImpl$Variables$Mutation$BulkUpdateScenes(this._instance, this._then);

  final Variables$Mutation$BulkUpdateScenes _instance;

  final TRes Function(Variables$Mutation$BulkUpdateScenes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$BulkUpdateScenes._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$BulkSceneUpdateInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$BulkUpdateScenes<TRes>
    implements CopyWith$Variables$Mutation$BulkUpdateScenes<TRes> {
  _CopyWithStubImpl$Variables$Mutation$BulkUpdateScenes(this._res);

  TRes _res;

  call({Input$BulkSceneUpdateInput? input}) => _res;
}

class Mutation$BulkUpdateScenes {
  Mutation$BulkUpdateScenes({
    this.bulkSceneUpdate,
    this.$__typename = 'Mutation',
  });

  factory Mutation$BulkUpdateScenes.fromJson(Map<String, dynamic> json) {
    final l$bulkSceneUpdate = json['bulkSceneUpdate'];
    final l$$__typename = json['__typename'];
    return Mutation$BulkUpdateScenes(
      bulkSceneUpdate: (l$bulkSceneUpdate as List<dynamic>?)
          ?.map(
            (e) => Mutation$BulkUpdateScenes$bulkSceneUpdate.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Mutation$BulkUpdateScenes$bulkSceneUpdate>? bulkSceneUpdate;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$bulkSceneUpdate = bulkSceneUpdate;
    _resultData['bulkSceneUpdate'] = l$bulkSceneUpdate
        ?.map((e) => e.toJson())
        .toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$bulkSceneUpdate = bulkSceneUpdate;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$bulkSceneUpdate == null
          ? null
          : Object.hashAll(l$bulkSceneUpdate.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$BulkUpdateScenes ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$bulkSceneUpdate = bulkSceneUpdate;
    final lOther$bulkSceneUpdate = other.bulkSceneUpdate;
    if (l$bulkSceneUpdate != null && lOther$bulkSceneUpdate != null) {
      if (l$bulkSceneUpdate.length != lOther$bulkSceneUpdate.length) {
        return false;
      }
      for (int i = 0; i < l$bulkSceneUpdate.length; i++) {
        final l$bulkSceneUpdate$entry = l$bulkSceneUpdate[i];
        final lOther$bulkSceneUpdate$entry = lOther$bulkSceneUpdate[i];
        if (l$bulkSceneUpdate$entry != lOther$bulkSceneUpdate$entry) {
          return false;
        }
      }
    } else if (l$bulkSceneUpdate != lOther$bulkSceneUpdate) {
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

extension UtilityExtension$Mutation$BulkUpdateScenes
    on Mutation$BulkUpdateScenes {
  CopyWith$Mutation$BulkUpdateScenes<Mutation$BulkUpdateScenes> get copyWith =>
      CopyWith$Mutation$BulkUpdateScenes(this, (i) => i);
}

abstract class CopyWith$Mutation$BulkUpdateScenes<TRes> {
  factory CopyWith$Mutation$BulkUpdateScenes(
    Mutation$BulkUpdateScenes instance,
    TRes Function(Mutation$BulkUpdateScenes) then,
  ) = _CopyWithImpl$Mutation$BulkUpdateScenes;

  factory CopyWith$Mutation$BulkUpdateScenes.stub(TRes res) =
      _CopyWithStubImpl$Mutation$BulkUpdateScenes;

  TRes call({
    List<Mutation$BulkUpdateScenes$bulkSceneUpdate>? bulkSceneUpdate,
    String? $__typename,
  });
  TRes bulkSceneUpdate(
    Iterable<Mutation$BulkUpdateScenes$bulkSceneUpdate>? Function(
      Iterable<
        CopyWith$Mutation$BulkUpdateScenes$bulkSceneUpdate<
          Mutation$BulkUpdateScenes$bulkSceneUpdate
        >
      >?,
    )
    _fn,
  );
}

class _CopyWithImpl$Mutation$BulkUpdateScenes<TRes>
    implements CopyWith$Mutation$BulkUpdateScenes<TRes> {
  _CopyWithImpl$Mutation$BulkUpdateScenes(this._instance, this._then);

  final Mutation$BulkUpdateScenes _instance;

  final TRes Function(Mutation$BulkUpdateScenes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? bulkSceneUpdate = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$BulkUpdateScenes(
      bulkSceneUpdate: bulkSceneUpdate == _undefined
          ? _instance.bulkSceneUpdate
          : (bulkSceneUpdate
                as List<Mutation$BulkUpdateScenes$bulkSceneUpdate>?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes bulkSceneUpdate(
    Iterable<Mutation$BulkUpdateScenes$bulkSceneUpdate>? Function(
      Iterable<
        CopyWith$Mutation$BulkUpdateScenes$bulkSceneUpdate<
          Mutation$BulkUpdateScenes$bulkSceneUpdate
        >
      >?,
    )
    _fn,
  ) => call(
    bulkSceneUpdate: _fn(
      _instance.bulkSceneUpdate?.map(
        (e) => CopyWith$Mutation$BulkUpdateScenes$bulkSceneUpdate(e, (i) => i),
      ),
    )?.toList(),
  );
}

class _CopyWithStubImpl$Mutation$BulkUpdateScenes<TRes>
    implements CopyWith$Mutation$BulkUpdateScenes<TRes> {
  _CopyWithStubImpl$Mutation$BulkUpdateScenes(this._res);

  TRes _res;

  call({
    List<Mutation$BulkUpdateScenes$bulkSceneUpdate>? bulkSceneUpdate,
    String? $__typename,
  }) => _res;

  bulkSceneUpdate(_fn) => _res;
}

const documentNodeMutationBulkUpdateScenes = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'BulkUpdateScenes'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'BulkSceneUpdateInput'),
            isNonNull: true,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'bulkSceneUpdate'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'input'),
                value: VariableNode(name: NameNode(value: 'input')),
              ),
            ],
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
  ],
);
Mutation$BulkUpdateScenes _parserFn$Mutation$BulkUpdateScenes(
  Map<String, dynamic> data,
) => Mutation$BulkUpdateScenes.fromJson(data);
typedef OnMutationCompleted$Mutation$BulkUpdateScenes = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$BulkUpdateScenes?,
);

class Options$Mutation$BulkUpdateScenes
    extends graphql.MutationOptions<Mutation$BulkUpdateScenes> {
  Options$Mutation$BulkUpdateScenes({
    String? operationName,
    required Variables$Mutation$BulkUpdateScenes variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$BulkUpdateScenes? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$BulkUpdateScenes? onCompleted,
    graphql.OnMutationUpdate<Mutation$BulkUpdateScenes>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$BulkUpdateScenes(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationBulkUpdateScenes,
         parserFn: _parserFn$Mutation$BulkUpdateScenes,
       );

  final OnMutationCompleted$Mutation$BulkUpdateScenes? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$BulkUpdateScenes
    extends graphql.WatchQueryOptions<Mutation$BulkUpdateScenes> {
  WatchOptions$Mutation$BulkUpdateScenes({
    String? operationName,
    required Variables$Mutation$BulkUpdateScenes variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$BulkUpdateScenes? typedOptimisticResult,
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
         document: documentNodeMutationBulkUpdateScenes,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$BulkUpdateScenes,
       );
}

extension ClientExtension$Mutation$BulkUpdateScenes on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$BulkUpdateScenes>>
  mutate$BulkUpdateScenes(Options$Mutation$BulkUpdateScenes options) async =>
      await this.mutate(options);

  graphql.ObservableQuery<Mutation$BulkUpdateScenes>
  watchMutation$BulkUpdateScenes(
    WatchOptions$Mutation$BulkUpdateScenes options,
  ) => this.watchMutation(options);
}

class Mutation$BulkUpdateScenes$HookResult {
  Mutation$BulkUpdateScenes$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$BulkUpdateScenes runMutation;

  final graphql.QueryResult<Mutation$BulkUpdateScenes> result;
}

Mutation$BulkUpdateScenes$HookResult useMutation$BulkUpdateScenes([
  WidgetOptions$Mutation$BulkUpdateScenes? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$BulkUpdateScenes(),
  );
  return Mutation$BulkUpdateScenes$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$BulkUpdateScenes>
useWatchMutation$BulkUpdateScenes(
  WatchOptions$Mutation$BulkUpdateScenes options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$BulkUpdateScenes
    extends graphql.MutationOptions<Mutation$BulkUpdateScenes> {
  WidgetOptions$Mutation$BulkUpdateScenes({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$BulkUpdateScenes? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$BulkUpdateScenes? onCompleted,
    graphql.OnMutationUpdate<Mutation$BulkUpdateScenes>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$BulkUpdateScenes(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationBulkUpdateScenes,
         parserFn: _parserFn$Mutation$BulkUpdateScenes,
       );

  final OnMutationCompleted$Mutation$BulkUpdateScenes? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$BulkUpdateScenes =
    graphql.MultiSourceResult<Mutation$BulkUpdateScenes> Function(
      Variables$Mutation$BulkUpdateScenes, {
      Object? optimisticResult,
      Mutation$BulkUpdateScenes? typedOptimisticResult,
    });
typedef Builder$Mutation$BulkUpdateScenes = widgets.Widget Function(
  RunMutation$Mutation$BulkUpdateScenes,
  graphql.QueryResult<Mutation$BulkUpdateScenes>?,
);

class Mutation$BulkUpdateScenes$Widget
    extends graphql_flutter.Mutation<Mutation$BulkUpdateScenes> {
  Mutation$BulkUpdateScenes$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$BulkUpdateScenes? options,
    required Builder$Mutation$BulkUpdateScenes builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$BulkUpdateScenes(),
         builder: (run, result) => builder(
           (variables, {optimisticResult, typedOptimisticResult}) => run(
             variables.toJson(),
             optimisticResult:
                 optimisticResult ?? typedOptimisticResult?.toJson(),
           ),
           result,
         ),
       );
}

class Mutation$BulkUpdateScenes$bulkSceneUpdate {
  Mutation$BulkUpdateScenes$bulkSceneUpdate({
    required this.id,
    this.$__typename = 'Scene',
  });

  factory Mutation$BulkUpdateScenes$bulkSceneUpdate.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Mutation$BulkUpdateScenes$bulkSceneUpdate(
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
    if (other is! Mutation$BulkUpdateScenes$bulkSceneUpdate ||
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

extension UtilityExtension$Mutation$BulkUpdateScenes$bulkSceneUpdate
    on Mutation$BulkUpdateScenes$bulkSceneUpdate {
  CopyWith$Mutation$BulkUpdateScenes$bulkSceneUpdate<
    Mutation$BulkUpdateScenes$bulkSceneUpdate
  >
  get copyWith =>
      CopyWith$Mutation$BulkUpdateScenes$bulkSceneUpdate(this, (i) => i);
}

abstract class CopyWith$Mutation$BulkUpdateScenes$bulkSceneUpdate<TRes> {
  factory CopyWith$Mutation$BulkUpdateScenes$bulkSceneUpdate(
    Mutation$BulkUpdateScenes$bulkSceneUpdate instance,
    TRes Function(Mutation$BulkUpdateScenes$bulkSceneUpdate) then,
  ) = _CopyWithImpl$Mutation$BulkUpdateScenes$bulkSceneUpdate;

  factory CopyWith$Mutation$BulkUpdateScenes$bulkSceneUpdate.stub(TRes res) =
      _CopyWithStubImpl$Mutation$BulkUpdateScenes$bulkSceneUpdate;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Mutation$BulkUpdateScenes$bulkSceneUpdate<TRes>
    implements CopyWith$Mutation$BulkUpdateScenes$bulkSceneUpdate<TRes> {
  _CopyWithImpl$Mutation$BulkUpdateScenes$bulkSceneUpdate(
    this._instance,
    this._then,
  );

  final Mutation$BulkUpdateScenes$bulkSceneUpdate _instance;

  final TRes Function(Mutation$BulkUpdateScenes$bulkSceneUpdate) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Mutation$BulkUpdateScenes$bulkSceneUpdate(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Mutation$BulkUpdateScenes$bulkSceneUpdate<TRes>
    implements CopyWith$Mutation$BulkUpdateScenes$bulkSceneUpdate<TRes> {
  _CopyWithStubImpl$Mutation$BulkUpdateScenes$bulkSceneUpdate(this._res);

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}

class Variables$Mutation$BulkUpdateImages {
  factory Variables$Mutation$BulkUpdateImages({
    required Input$BulkImageUpdateInput input,
  }) => Variables$Mutation$BulkUpdateImages._({r'input': input});

  Variables$Mutation$BulkUpdateImages._(this._$data);

  factory Variables$Mutation$BulkUpdateImages.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$BulkImageUpdateInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$BulkUpdateImages._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$BulkImageUpdateInput get input =>
      (_$data['input'] as Input$BulkImageUpdateInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$BulkUpdateImages<
    Variables$Mutation$BulkUpdateImages
  >
  get copyWith => CopyWith$Variables$Mutation$BulkUpdateImages(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$BulkUpdateImages ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$input = input;
    final lOther$input = other.input;
    if (l$input != lOther$input) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$input = input;
    return Object.hashAll([l$input]);
  }
}

abstract class CopyWith$Variables$Mutation$BulkUpdateImages<TRes> {
  factory CopyWith$Variables$Mutation$BulkUpdateImages(
    Variables$Mutation$BulkUpdateImages instance,
    TRes Function(Variables$Mutation$BulkUpdateImages) then,
  ) = _CopyWithImpl$Variables$Mutation$BulkUpdateImages;

  factory CopyWith$Variables$Mutation$BulkUpdateImages.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$BulkUpdateImages;

  TRes call({Input$BulkImageUpdateInput? input});
}

class _CopyWithImpl$Variables$Mutation$BulkUpdateImages<TRes>
    implements CopyWith$Variables$Mutation$BulkUpdateImages<TRes> {
  _CopyWithImpl$Variables$Mutation$BulkUpdateImages(this._instance, this._then);

  final Variables$Mutation$BulkUpdateImages _instance;

  final TRes Function(Variables$Mutation$BulkUpdateImages) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$BulkUpdateImages._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$BulkImageUpdateInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$BulkUpdateImages<TRes>
    implements CopyWith$Variables$Mutation$BulkUpdateImages<TRes> {
  _CopyWithStubImpl$Variables$Mutation$BulkUpdateImages(this._res);

  TRes _res;

  call({Input$BulkImageUpdateInput? input}) => _res;
}

class Mutation$BulkUpdateImages {
  Mutation$BulkUpdateImages({
    this.bulkImageUpdate,
    this.$__typename = 'Mutation',
  });

  factory Mutation$BulkUpdateImages.fromJson(Map<String, dynamic> json) {
    final l$bulkImageUpdate = json['bulkImageUpdate'];
    final l$$__typename = json['__typename'];
    return Mutation$BulkUpdateImages(
      bulkImageUpdate: (l$bulkImageUpdate as List<dynamic>?)
          ?.map(
            (e) => Mutation$BulkUpdateImages$bulkImageUpdate.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Mutation$BulkUpdateImages$bulkImageUpdate>? bulkImageUpdate;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$bulkImageUpdate = bulkImageUpdate;
    _resultData['bulkImageUpdate'] = l$bulkImageUpdate
        ?.map((e) => e.toJson())
        .toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$bulkImageUpdate = bulkImageUpdate;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$bulkImageUpdate == null
          ? null
          : Object.hashAll(l$bulkImageUpdate.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$BulkUpdateImages ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$bulkImageUpdate = bulkImageUpdate;
    final lOther$bulkImageUpdate = other.bulkImageUpdate;
    if (l$bulkImageUpdate != null && lOther$bulkImageUpdate != null) {
      if (l$bulkImageUpdate.length != lOther$bulkImageUpdate.length) {
        return false;
      }
      for (int i = 0; i < l$bulkImageUpdate.length; i++) {
        final l$bulkImageUpdate$entry = l$bulkImageUpdate[i];
        final lOther$bulkImageUpdate$entry = lOther$bulkImageUpdate[i];
        if (l$bulkImageUpdate$entry != lOther$bulkImageUpdate$entry) {
          return false;
        }
      }
    } else if (l$bulkImageUpdate != lOther$bulkImageUpdate) {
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

extension UtilityExtension$Mutation$BulkUpdateImages
    on Mutation$BulkUpdateImages {
  CopyWith$Mutation$BulkUpdateImages<Mutation$BulkUpdateImages> get copyWith =>
      CopyWith$Mutation$BulkUpdateImages(this, (i) => i);
}

abstract class CopyWith$Mutation$BulkUpdateImages<TRes> {
  factory CopyWith$Mutation$BulkUpdateImages(
    Mutation$BulkUpdateImages instance,
    TRes Function(Mutation$BulkUpdateImages) then,
  ) = _CopyWithImpl$Mutation$BulkUpdateImages;

  factory CopyWith$Mutation$BulkUpdateImages.stub(TRes res) =
      _CopyWithStubImpl$Mutation$BulkUpdateImages;

  TRes call({
    List<Mutation$BulkUpdateImages$bulkImageUpdate>? bulkImageUpdate,
    String? $__typename,
  });
  TRes bulkImageUpdate(
    Iterable<Mutation$BulkUpdateImages$bulkImageUpdate>? Function(
      Iterable<
        CopyWith$Mutation$BulkUpdateImages$bulkImageUpdate<
          Mutation$BulkUpdateImages$bulkImageUpdate
        >
      >?,
    )
    _fn,
  );
}

class _CopyWithImpl$Mutation$BulkUpdateImages<TRes>
    implements CopyWith$Mutation$BulkUpdateImages<TRes> {
  _CopyWithImpl$Mutation$BulkUpdateImages(this._instance, this._then);

  final Mutation$BulkUpdateImages _instance;

  final TRes Function(Mutation$BulkUpdateImages) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? bulkImageUpdate = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$BulkUpdateImages(
      bulkImageUpdate: bulkImageUpdate == _undefined
          ? _instance.bulkImageUpdate
          : (bulkImageUpdate
                as List<Mutation$BulkUpdateImages$bulkImageUpdate>?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes bulkImageUpdate(
    Iterable<Mutation$BulkUpdateImages$bulkImageUpdate>? Function(
      Iterable<
        CopyWith$Mutation$BulkUpdateImages$bulkImageUpdate<
          Mutation$BulkUpdateImages$bulkImageUpdate
        >
      >?,
    )
    _fn,
  ) => call(
    bulkImageUpdate: _fn(
      _instance.bulkImageUpdate?.map(
        (e) => CopyWith$Mutation$BulkUpdateImages$bulkImageUpdate(e, (i) => i),
      ),
    )?.toList(),
  );
}

class _CopyWithStubImpl$Mutation$BulkUpdateImages<TRes>
    implements CopyWith$Mutation$BulkUpdateImages<TRes> {
  _CopyWithStubImpl$Mutation$BulkUpdateImages(this._res);

  TRes _res;

  call({
    List<Mutation$BulkUpdateImages$bulkImageUpdate>? bulkImageUpdate,
    String? $__typename,
  }) => _res;

  bulkImageUpdate(_fn) => _res;
}

const documentNodeMutationBulkUpdateImages = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'BulkUpdateImages'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'BulkImageUpdateInput'),
            isNonNull: true,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'bulkImageUpdate'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'input'),
                value: VariableNode(name: NameNode(value: 'input')),
              ),
            ],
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
  ],
);
Mutation$BulkUpdateImages _parserFn$Mutation$BulkUpdateImages(
  Map<String, dynamic> data,
) => Mutation$BulkUpdateImages.fromJson(data);
typedef OnMutationCompleted$Mutation$BulkUpdateImages = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$BulkUpdateImages?,
);

class Options$Mutation$BulkUpdateImages
    extends graphql.MutationOptions<Mutation$BulkUpdateImages> {
  Options$Mutation$BulkUpdateImages({
    String? operationName,
    required Variables$Mutation$BulkUpdateImages variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$BulkUpdateImages? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$BulkUpdateImages? onCompleted,
    graphql.OnMutationUpdate<Mutation$BulkUpdateImages>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$BulkUpdateImages(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationBulkUpdateImages,
         parserFn: _parserFn$Mutation$BulkUpdateImages,
       );

  final OnMutationCompleted$Mutation$BulkUpdateImages? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$BulkUpdateImages
    extends graphql.WatchQueryOptions<Mutation$BulkUpdateImages> {
  WatchOptions$Mutation$BulkUpdateImages({
    String? operationName,
    required Variables$Mutation$BulkUpdateImages variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$BulkUpdateImages? typedOptimisticResult,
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
         document: documentNodeMutationBulkUpdateImages,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$BulkUpdateImages,
       );
}

extension ClientExtension$Mutation$BulkUpdateImages on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$BulkUpdateImages>>
  mutate$BulkUpdateImages(Options$Mutation$BulkUpdateImages options) async =>
      await this.mutate(options);

  graphql.ObservableQuery<Mutation$BulkUpdateImages>
  watchMutation$BulkUpdateImages(
    WatchOptions$Mutation$BulkUpdateImages options,
  ) => this.watchMutation(options);
}

class Mutation$BulkUpdateImages$HookResult {
  Mutation$BulkUpdateImages$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$BulkUpdateImages runMutation;

  final graphql.QueryResult<Mutation$BulkUpdateImages> result;
}

Mutation$BulkUpdateImages$HookResult useMutation$BulkUpdateImages([
  WidgetOptions$Mutation$BulkUpdateImages? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$BulkUpdateImages(),
  );
  return Mutation$BulkUpdateImages$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$BulkUpdateImages>
useWatchMutation$BulkUpdateImages(
  WatchOptions$Mutation$BulkUpdateImages options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$BulkUpdateImages
    extends graphql.MutationOptions<Mutation$BulkUpdateImages> {
  WidgetOptions$Mutation$BulkUpdateImages({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$BulkUpdateImages? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$BulkUpdateImages? onCompleted,
    graphql.OnMutationUpdate<Mutation$BulkUpdateImages>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$BulkUpdateImages(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationBulkUpdateImages,
         parserFn: _parserFn$Mutation$BulkUpdateImages,
       );

  final OnMutationCompleted$Mutation$BulkUpdateImages? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$BulkUpdateImages =
    graphql.MultiSourceResult<Mutation$BulkUpdateImages> Function(
      Variables$Mutation$BulkUpdateImages, {
      Object? optimisticResult,
      Mutation$BulkUpdateImages? typedOptimisticResult,
    });
typedef Builder$Mutation$BulkUpdateImages = widgets.Widget Function(
  RunMutation$Mutation$BulkUpdateImages,
  graphql.QueryResult<Mutation$BulkUpdateImages>?,
);

class Mutation$BulkUpdateImages$Widget
    extends graphql_flutter.Mutation<Mutation$BulkUpdateImages> {
  Mutation$BulkUpdateImages$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$BulkUpdateImages? options,
    required Builder$Mutation$BulkUpdateImages builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$BulkUpdateImages(),
         builder: (run, result) => builder(
           (variables, {optimisticResult, typedOptimisticResult}) => run(
             variables.toJson(),
             optimisticResult:
                 optimisticResult ?? typedOptimisticResult?.toJson(),
           ),
           result,
         ),
       );
}

class Mutation$BulkUpdateImages$bulkImageUpdate {
  Mutation$BulkUpdateImages$bulkImageUpdate({
    required this.id,
    this.$__typename = 'Image',
  });

  factory Mutation$BulkUpdateImages$bulkImageUpdate.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Mutation$BulkUpdateImages$bulkImageUpdate(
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
    if (other is! Mutation$BulkUpdateImages$bulkImageUpdate ||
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

extension UtilityExtension$Mutation$BulkUpdateImages$bulkImageUpdate
    on Mutation$BulkUpdateImages$bulkImageUpdate {
  CopyWith$Mutation$BulkUpdateImages$bulkImageUpdate<
    Mutation$BulkUpdateImages$bulkImageUpdate
  >
  get copyWith =>
      CopyWith$Mutation$BulkUpdateImages$bulkImageUpdate(this, (i) => i);
}

abstract class CopyWith$Mutation$BulkUpdateImages$bulkImageUpdate<TRes> {
  factory CopyWith$Mutation$BulkUpdateImages$bulkImageUpdate(
    Mutation$BulkUpdateImages$bulkImageUpdate instance,
    TRes Function(Mutation$BulkUpdateImages$bulkImageUpdate) then,
  ) = _CopyWithImpl$Mutation$BulkUpdateImages$bulkImageUpdate;

  factory CopyWith$Mutation$BulkUpdateImages$bulkImageUpdate.stub(TRes res) =
      _CopyWithStubImpl$Mutation$BulkUpdateImages$bulkImageUpdate;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Mutation$BulkUpdateImages$bulkImageUpdate<TRes>
    implements CopyWith$Mutation$BulkUpdateImages$bulkImageUpdate<TRes> {
  _CopyWithImpl$Mutation$BulkUpdateImages$bulkImageUpdate(
    this._instance,
    this._then,
  );

  final Mutation$BulkUpdateImages$bulkImageUpdate _instance;

  final TRes Function(Mutation$BulkUpdateImages$bulkImageUpdate) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Mutation$BulkUpdateImages$bulkImageUpdate(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Mutation$BulkUpdateImages$bulkImageUpdate<TRes>
    implements CopyWith$Mutation$BulkUpdateImages$bulkImageUpdate<TRes> {
  _CopyWithStubImpl$Mutation$BulkUpdateImages$bulkImageUpdate(this._res);

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}

class Variables$Mutation$BulkUpdateGalleries {
  factory Variables$Mutation$BulkUpdateGalleries({
    required Input$BulkGalleryUpdateInput input,
  }) => Variables$Mutation$BulkUpdateGalleries._({r'input': input});

  Variables$Mutation$BulkUpdateGalleries._(this._$data);

  factory Variables$Mutation$BulkUpdateGalleries.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$BulkGalleryUpdateInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$BulkUpdateGalleries._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$BulkGalleryUpdateInput get input =>
      (_$data['input'] as Input$BulkGalleryUpdateInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$BulkUpdateGalleries<
    Variables$Mutation$BulkUpdateGalleries
  >
  get copyWith =>
      CopyWith$Variables$Mutation$BulkUpdateGalleries(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$BulkUpdateGalleries ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$input = input;
    final lOther$input = other.input;
    if (l$input != lOther$input) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$input = input;
    return Object.hashAll([l$input]);
  }
}

abstract class CopyWith$Variables$Mutation$BulkUpdateGalleries<TRes> {
  factory CopyWith$Variables$Mutation$BulkUpdateGalleries(
    Variables$Mutation$BulkUpdateGalleries instance,
    TRes Function(Variables$Mutation$BulkUpdateGalleries) then,
  ) = _CopyWithImpl$Variables$Mutation$BulkUpdateGalleries;

  factory CopyWith$Variables$Mutation$BulkUpdateGalleries.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$BulkUpdateGalleries;

  TRes call({Input$BulkGalleryUpdateInput? input});
}

class _CopyWithImpl$Variables$Mutation$BulkUpdateGalleries<TRes>
    implements CopyWith$Variables$Mutation$BulkUpdateGalleries<TRes> {
  _CopyWithImpl$Variables$Mutation$BulkUpdateGalleries(
    this._instance,
    this._then,
  );

  final Variables$Mutation$BulkUpdateGalleries _instance;

  final TRes Function(Variables$Mutation$BulkUpdateGalleries) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$BulkUpdateGalleries._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$BulkGalleryUpdateInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$BulkUpdateGalleries<TRes>
    implements CopyWith$Variables$Mutation$BulkUpdateGalleries<TRes> {
  _CopyWithStubImpl$Variables$Mutation$BulkUpdateGalleries(this._res);

  TRes _res;

  call({Input$BulkGalleryUpdateInput? input}) => _res;
}

class Mutation$BulkUpdateGalleries {
  Mutation$BulkUpdateGalleries({
    this.bulkGalleryUpdate,
    this.$__typename = 'Mutation',
  });

  factory Mutation$BulkUpdateGalleries.fromJson(Map<String, dynamic> json) {
    final l$bulkGalleryUpdate = json['bulkGalleryUpdate'];
    final l$$__typename = json['__typename'];
    return Mutation$BulkUpdateGalleries(
      bulkGalleryUpdate: (l$bulkGalleryUpdate as List<dynamic>?)
          ?.map(
            (e) => Mutation$BulkUpdateGalleries$bulkGalleryUpdate.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Mutation$BulkUpdateGalleries$bulkGalleryUpdate>? bulkGalleryUpdate;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$bulkGalleryUpdate = bulkGalleryUpdate;
    _resultData['bulkGalleryUpdate'] = l$bulkGalleryUpdate
        ?.map((e) => e.toJson())
        .toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$bulkGalleryUpdate = bulkGalleryUpdate;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$bulkGalleryUpdate == null
          ? null
          : Object.hashAll(l$bulkGalleryUpdate.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$BulkUpdateGalleries ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$bulkGalleryUpdate = bulkGalleryUpdate;
    final lOther$bulkGalleryUpdate = other.bulkGalleryUpdate;
    if (l$bulkGalleryUpdate != null && lOther$bulkGalleryUpdate != null) {
      if (l$bulkGalleryUpdate.length != lOther$bulkGalleryUpdate.length) {
        return false;
      }
      for (int i = 0; i < l$bulkGalleryUpdate.length; i++) {
        final l$bulkGalleryUpdate$entry = l$bulkGalleryUpdate[i];
        final lOther$bulkGalleryUpdate$entry = lOther$bulkGalleryUpdate[i];
        if (l$bulkGalleryUpdate$entry != lOther$bulkGalleryUpdate$entry) {
          return false;
        }
      }
    } else if (l$bulkGalleryUpdate != lOther$bulkGalleryUpdate) {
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

extension UtilityExtension$Mutation$BulkUpdateGalleries
    on Mutation$BulkUpdateGalleries {
  CopyWith$Mutation$BulkUpdateGalleries<Mutation$BulkUpdateGalleries>
  get copyWith => CopyWith$Mutation$BulkUpdateGalleries(this, (i) => i);
}

abstract class CopyWith$Mutation$BulkUpdateGalleries<TRes> {
  factory CopyWith$Mutation$BulkUpdateGalleries(
    Mutation$BulkUpdateGalleries instance,
    TRes Function(Mutation$BulkUpdateGalleries) then,
  ) = _CopyWithImpl$Mutation$BulkUpdateGalleries;

  factory CopyWith$Mutation$BulkUpdateGalleries.stub(TRes res) =
      _CopyWithStubImpl$Mutation$BulkUpdateGalleries;

  TRes call({
    List<Mutation$BulkUpdateGalleries$bulkGalleryUpdate>? bulkGalleryUpdate,
    String? $__typename,
  });
  TRes bulkGalleryUpdate(
    Iterable<Mutation$BulkUpdateGalleries$bulkGalleryUpdate>? Function(
      Iterable<
        CopyWith$Mutation$BulkUpdateGalleries$bulkGalleryUpdate<
          Mutation$BulkUpdateGalleries$bulkGalleryUpdate
        >
      >?,
    )
    _fn,
  );
}

class _CopyWithImpl$Mutation$BulkUpdateGalleries<TRes>
    implements CopyWith$Mutation$BulkUpdateGalleries<TRes> {
  _CopyWithImpl$Mutation$BulkUpdateGalleries(this._instance, this._then);

  final Mutation$BulkUpdateGalleries _instance;

  final TRes Function(Mutation$BulkUpdateGalleries) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? bulkGalleryUpdate = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$BulkUpdateGalleries(
      bulkGalleryUpdate: bulkGalleryUpdate == _undefined
          ? _instance.bulkGalleryUpdate
          : (bulkGalleryUpdate
                as List<Mutation$BulkUpdateGalleries$bulkGalleryUpdate>?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes bulkGalleryUpdate(
    Iterable<Mutation$BulkUpdateGalleries$bulkGalleryUpdate>? Function(
      Iterable<
        CopyWith$Mutation$BulkUpdateGalleries$bulkGalleryUpdate<
          Mutation$BulkUpdateGalleries$bulkGalleryUpdate
        >
      >?,
    )
    _fn,
  ) => call(
    bulkGalleryUpdate: _fn(
      _instance.bulkGalleryUpdate?.map(
        (e) => CopyWith$Mutation$BulkUpdateGalleries$bulkGalleryUpdate(
          e,
          (i) => i,
        ),
      ),
    )?.toList(),
  );
}

class _CopyWithStubImpl$Mutation$BulkUpdateGalleries<TRes>
    implements CopyWith$Mutation$BulkUpdateGalleries<TRes> {
  _CopyWithStubImpl$Mutation$BulkUpdateGalleries(this._res);

  TRes _res;

  call({
    List<Mutation$BulkUpdateGalleries$bulkGalleryUpdate>? bulkGalleryUpdate,
    String? $__typename,
  }) => _res;

  bulkGalleryUpdate(_fn) => _res;
}

const documentNodeMutationBulkUpdateGalleries = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'BulkUpdateGalleries'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'BulkGalleryUpdateInput'),
            isNonNull: true,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'bulkGalleryUpdate'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'input'),
                value: VariableNode(name: NameNode(value: 'input')),
              ),
            ],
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
  ],
);
Mutation$BulkUpdateGalleries _parserFn$Mutation$BulkUpdateGalleries(
  Map<String, dynamic> data,
) => Mutation$BulkUpdateGalleries.fromJson(data);
typedef OnMutationCompleted$Mutation$BulkUpdateGalleries =
    FutureOr<void> Function(
      Map<String, dynamic>?,
      Mutation$BulkUpdateGalleries?,
    );

class Options$Mutation$BulkUpdateGalleries
    extends graphql.MutationOptions<Mutation$BulkUpdateGalleries> {
  Options$Mutation$BulkUpdateGalleries({
    String? operationName,
    required Variables$Mutation$BulkUpdateGalleries variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$BulkUpdateGalleries? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$BulkUpdateGalleries? onCompleted,
    graphql.OnMutationUpdate<Mutation$BulkUpdateGalleries>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$BulkUpdateGalleries(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationBulkUpdateGalleries,
         parserFn: _parserFn$Mutation$BulkUpdateGalleries,
       );

  final OnMutationCompleted$Mutation$BulkUpdateGalleries? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$BulkUpdateGalleries
    extends graphql.WatchQueryOptions<Mutation$BulkUpdateGalleries> {
  WatchOptions$Mutation$BulkUpdateGalleries({
    String? operationName,
    required Variables$Mutation$BulkUpdateGalleries variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$BulkUpdateGalleries? typedOptimisticResult,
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
         document: documentNodeMutationBulkUpdateGalleries,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$BulkUpdateGalleries,
       );
}

extension ClientExtension$Mutation$BulkUpdateGalleries
    on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$BulkUpdateGalleries>>
  mutate$BulkUpdateGalleries(
    Options$Mutation$BulkUpdateGalleries options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$BulkUpdateGalleries>
  watchMutation$BulkUpdateGalleries(
    WatchOptions$Mutation$BulkUpdateGalleries options,
  ) => this.watchMutation(options);
}

class Mutation$BulkUpdateGalleries$HookResult {
  Mutation$BulkUpdateGalleries$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$BulkUpdateGalleries runMutation;

  final graphql.QueryResult<Mutation$BulkUpdateGalleries> result;
}

Mutation$BulkUpdateGalleries$HookResult useMutation$BulkUpdateGalleries([
  WidgetOptions$Mutation$BulkUpdateGalleries? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$BulkUpdateGalleries(),
  );
  return Mutation$BulkUpdateGalleries$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$BulkUpdateGalleries>
useWatchMutation$BulkUpdateGalleries(
  WatchOptions$Mutation$BulkUpdateGalleries options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$BulkUpdateGalleries
    extends graphql.MutationOptions<Mutation$BulkUpdateGalleries> {
  WidgetOptions$Mutation$BulkUpdateGalleries({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$BulkUpdateGalleries? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$BulkUpdateGalleries? onCompleted,
    graphql.OnMutationUpdate<Mutation$BulkUpdateGalleries>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$BulkUpdateGalleries(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationBulkUpdateGalleries,
         parserFn: _parserFn$Mutation$BulkUpdateGalleries,
       );

  final OnMutationCompleted$Mutation$BulkUpdateGalleries? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$BulkUpdateGalleries =
    graphql.MultiSourceResult<Mutation$BulkUpdateGalleries> Function(
      Variables$Mutation$BulkUpdateGalleries, {
      Object? optimisticResult,
      Mutation$BulkUpdateGalleries? typedOptimisticResult,
    });
typedef Builder$Mutation$BulkUpdateGalleries = widgets.Widget Function(
  RunMutation$Mutation$BulkUpdateGalleries,
  graphql.QueryResult<Mutation$BulkUpdateGalleries>?,
);

class Mutation$BulkUpdateGalleries$Widget
    extends graphql_flutter.Mutation<Mutation$BulkUpdateGalleries> {
  Mutation$BulkUpdateGalleries$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$BulkUpdateGalleries? options,
    required Builder$Mutation$BulkUpdateGalleries builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$BulkUpdateGalleries(),
         builder: (run, result) => builder(
           (variables, {optimisticResult, typedOptimisticResult}) => run(
             variables.toJson(),
             optimisticResult:
                 optimisticResult ?? typedOptimisticResult?.toJson(),
           ),
           result,
         ),
       );
}

class Mutation$BulkUpdateGalleries$bulkGalleryUpdate {
  Mutation$BulkUpdateGalleries$bulkGalleryUpdate({
    required this.id,
    this.$__typename = 'Gallery',
  });

  factory Mutation$BulkUpdateGalleries$bulkGalleryUpdate.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Mutation$BulkUpdateGalleries$bulkGalleryUpdate(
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
    if (other is! Mutation$BulkUpdateGalleries$bulkGalleryUpdate ||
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

extension UtilityExtension$Mutation$BulkUpdateGalleries$bulkGalleryUpdate
    on Mutation$BulkUpdateGalleries$bulkGalleryUpdate {
  CopyWith$Mutation$BulkUpdateGalleries$bulkGalleryUpdate<
    Mutation$BulkUpdateGalleries$bulkGalleryUpdate
  >
  get copyWith =>
      CopyWith$Mutation$BulkUpdateGalleries$bulkGalleryUpdate(this, (i) => i);
}

abstract class CopyWith$Mutation$BulkUpdateGalleries$bulkGalleryUpdate<TRes> {
  factory CopyWith$Mutation$BulkUpdateGalleries$bulkGalleryUpdate(
    Mutation$BulkUpdateGalleries$bulkGalleryUpdate instance,
    TRes Function(Mutation$BulkUpdateGalleries$bulkGalleryUpdate) then,
  ) = _CopyWithImpl$Mutation$BulkUpdateGalleries$bulkGalleryUpdate;

  factory CopyWith$Mutation$BulkUpdateGalleries$bulkGalleryUpdate.stub(
    TRes res,
  ) = _CopyWithStubImpl$Mutation$BulkUpdateGalleries$bulkGalleryUpdate;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Mutation$BulkUpdateGalleries$bulkGalleryUpdate<TRes>
    implements CopyWith$Mutation$BulkUpdateGalleries$bulkGalleryUpdate<TRes> {
  _CopyWithImpl$Mutation$BulkUpdateGalleries$bulkGalleryUpdate(
    this._instance,
    this._then,
  );

  final Mutation$BulkUpdateGalleries$bulkGalleryUpdate _instance;

  final TRes Function(Mutation$BulkUpdateGalleries$bulkGalleryUpdate) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Mutation$BulkUpdateGalleries$bulkGalleryUpdate(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Mutation$BulkUpdateGalleries$bulkGalleryUpdate<TRes>
    implements CopyWith$Mutation$BulkUpdateGalleries$bulkGalleryUpdate<TRes> {
  _CopyWithStubImpl$Mutation$BulkUpdateGalleries$bulkGalleryUpdate(this._res);

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}

class Variables$Mutation$BulkUpdatePerformers {
  factory Variables$Mutation$BulkUpdatePerformers({
    required Input$BulkPerformerUpdateInput input,
  }) => Variables$Mutation$BulkUpdatePerformers._({r'input': input});

  Variables$Mutation$BulkUpdatePerformers._(this._$data);

  factory Variables$Mutation$BulkUpdatePerformers.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$BulkPerformerUpdateInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$BulkUpdatePerformers._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$BulkPerformerUpdateInput get input =>
      (_$data['input'] as Input$BulkPerformerUpdateInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$BulkUpdatePerformers<
    Variables$Mutation$BulkUpdatePerformers
  >
  get copyWith =>
      CopyWith$Variables$Mutation$BulkUpdatePerformers(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$BulkUpdatePerformers ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$input = input;
    final lOther$input = other.input;
    if (l$input != lOther$input) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$input = input;
    return Object.hashAll([l$input]);
  }
}

abstract class CopyWith$Variables$Mutation$BulkUpdatePerformers<TRes> {
  factory CopyWith$Variables$Mutation$BulkUpdatePerformers(
    Variables$Mutation$BulkUpdatePerformers instance,
    TRes Function(Variables$Mutation$BulkUpdatePerformers) then,
  ) = _CopyWithImpl$Variables$Mutation$BulkUpdatePerformers;

  factory CopyWith$Variables$Mutation$BulkUpdatePerformers.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$BulkUpdatePerformers;

  TRes call({Input$BulkPerformerUpdateInput? input});
}

class _CopyWithImpl$Variables$Mutation$BulkUpdatePerformers<TRes>
    implements CopyWith$Variables$Mutation$BulkUpdatePerformers<TRes> {
  _CopyWithImpl$Variables$Mutation$BulkUpdatePerformers(
    this._instance,
    this._then,
  );

  final Variables$Mutation$BulkUpdatePerformers _instance;

  final TRes Function(Variables$Mutation$BulkUpdatePerformers) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$BulkUpdatePerformers._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$BulkPerformerUpdateInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$BulkUpdatePerformers<TRes>
    implements CopyWith$Variables$Mutation$BulkUpdatePerformers<TRes> {
  _CopyWithStubImpl$Variables$Mutation$BulkUpdatePerformers(this._res);

  TRes _res;

  call({Input$BulkPerformerUpdateInput? input}) => _res;
}

class Mutation$BulkUpdatePerformers {
  Mutation$BulkUpdatePerformers({
    this.bulkPerformerUpdate,
    this.$__typename = 'Mutation',
  });

  factory Mutation$BulkUpdatePerformers.fromJson(Map<String, dynamic> json) {
    final l$bulkPerformerUpdate = json['bulkPerformerUpdate'];
    final l$$__typename = json['__typename'];
    return Mutation$BulkUpdatePerformers(
      bulkPerformerUpdate: (l$bulkPerformerUpdate as List<dynamic>?)
          ?.map(
            (e) => Mutation$BulkUpdatePerformers$bulkPerformerUpdate.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Mutation$BulkUpdatePerformers$bulkPerformerUpdate>?
  bulkPerformerUpdate;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$bulkPerformerUpdate = bulkPerformerUpdate;
    _resultData['bulkPerformerUpdate'] = l$bulkPerformerUpdate
        ?.map((e) => e.toJson())
        .toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$bulkPerformerUpdate = bulkPerformerUpdate;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$bulkPerformerUpdate == null
          ? null
          : Object.hashAll(l$bulkPerformerUpdate.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$BulkUpdatePerformers ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$bulkPerformerUpdate = bulkPerformerUpdate;
    final lOther$bulkPerformerUpdate = other.bulkPerformerUpdate;
    if (l$bulkPerformerUpdate != null && lOther$bulkPerformerUpdate != null) {
      if (l$bulkPerformerUpdate.length != lOther$bulkPerformerUpdate.length) {
        return false;
      }
      for (int i = 0; i < l$bulkPerformerUpdate.length; i++) {
        final l$bulkPerformerUpdate$entry = l$bulkPerformerUpdate[i];
        final lOther$bulkPerformerUpdate$entry = lOther$bulkPerformerUpdate[i];
        if (l$bulkPerformerUpdate$entry != lOther$bulkPerformerUpdate$entry) {
          return false;
        }
      }
    } else if (l$bulkPerformerUpdate != lOther$bulkPerformerUpdate) {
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

extension UtilityExtension$Mutation$BulkUpdatePerformers
    on Mutation$BulkUpdatePerformers {
  CopyWith$Mutation$BulkUpdatePerformers<Mutation$BulkUpdatePerformers>
  get copyWith => CopyWith$Mutation$BulkUpdatePerformers(this, (i) => i);
}

abstract class CopyWith$Mutation$BulkUpdatePerformers<TRes> {
  factory CopyWith$Mutation$BulkUpdatePerformers(
    Mutation$BulkUpdatePerformers instance,
    TRes Function(Mutation$BulkUpdatePerformers) then,
  ) = _CopyWithImpl$Mutation$BulkUpdatePerformers;

  factory CopyWith$Mutation$BulkUpdatePerformers.stub(TRes res) =
      _CopyWithStubImpl$Mutation$BulkUpdatePerformers;

  TRes call({
    List<Mutation$BulkUpdatePerformers$bulkPerformerUpdate>?
    bulkPerformerUpdate,
    String? $__typename,
  });
  TRes bulkPerformerUpdate(
    Iterable<Mutation$BulkUpdatePerformers$bulkPerformerUpdate>? Function(
      Iterable<
        CopyWith$Mutation$BulkUpdatePerformers$bulkPerformerUpdate<
          Mutation$BulkUpdatePerformers$bulkPerformerUpdate
        >
      >?,
    )
    _fn,
  );
}

class _CopyWithImpl$Mutation$BulkUpdatePerformers<TRes>
    implements CopyWith$Mutation$BulkUpdatePerformers<TRes> {
  _CopyWithImpl$Mutation$BulkUpdatePerformers(this._instance, this._then);

  final Mutation$BulkUpdatePerformers _instance;

  final TRes Function(Mutation$BulkUpdatePerformers) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? bulkPerformerUpdate = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$BulkUpdatePerformers(
      bulkPerformerUpdate: bulkPerformerUpdate == _undefined
          ? _instance.bulkPerformerUpdate
          : (bulkPerformerUpdate
                as List<Mutation$BulkUpdatePerformers$bulkPerformerUpdate>?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes bulkPerformerUpdate(
    Iterable<Mutation$BulkUpdatePerformers$bulkPerformerUpdate>? Function(
      Iterable<
        CopyWith$Mutation$BulkUpdatePerformers$bulkPerformerUpdate<
          Mutation$BulkUpdatePerformers$bulkPerformerUpdate
        >
      >?,
    )
    _fn,
  ) => call(
    bulkPerformerUpdate: _fn(
      _instance.bulkPerformerUpdate?.map(
        (e) => CopyWith$Mutation$BulkUpdatePerformers$bulkPerformerUpdate(
          e,
          (i) => i,
        ),
      ),
    )?.toList(),
  );
}

class _CopyWithStubImpl$Mutation$BulkUpdatePerformers<TRes>
    implements CopyWith$Mutation$BulkUpdatePerformers<TRes> {
  _CopyWithStubImpl$Mutation$BulkUpdatePerformers(this._res);

  TRes _res;

  call({
    List<Mutation$BulkUpdatePerformers$bulkPerformerUpdate>?
    bulkPerformerUpdate,
    String? $__typename,
  }) => _res;

  bulkPerformerUpdate(_fn) => _res;
}

const documentNodeMutationBulkUpdatePerformers = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'BulkUpdatePerformers'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'BulkPerformerUpdateInput'),
            isNonNull: true,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'bulkPerformerUpdate'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'input'),
                value: VariableNode(name: NameNode(value: 'input')),
              ),
            ],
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
  ],
);
Mutation$BulkUpdatePerformers _parserFn$Mutation$BulkUpdatePerformers(
  Map<String, dynamic> data,
) => Mutation$BulkUpdatePerformers.fromJson(data);
typedef OnMutationCompleted$Mutation$BulkUpdatePerformers =
    FutureOr<void> Function(
      Map<String, dynamic>?,
      Mutation$BulkUpdatePerformers?,
    );

class Options$Mutation$BulkUpdatePerformers
    extends graphql.MutationOptions<Mutation$BulkUpdatePerformers> {
  Options$Mutation$BulkUpdatePerformers({
    String? operationName,
    required Variables$Mutation$BulkUpdatePerformers variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$BulkUpdatePerformers? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$BulkUpdatePerformers? onCompleted,
    graphql.OnMutationUpdate<Mutation$BulkUpdatePerformers>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$BulkUpdatePerformers(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationBulkUpdatePerformers,
         parserFn: _parserFn$Mutation$BulkUpdatePerformers,
       );

  final OnMutationCompleted$Mutation$BulkUpdatePerformers?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$BulkUpdatePerformers
    extends graphql.WatchQueryOptions<Mutation$BulkUpdatePerformers> {
  WatchOptions$Mutation$BulkUpdatePerformers({
    String? operationName,
    required Variables$Mutation$BulkUpdatePerformers variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$BulkUpdatePerformers? typedOptimisticResult,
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
         document: documentNodeMutationBulkUpdatePerformers,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$BulkUpdatePerformers,
       );
}

extension ClientExtension$Mutation$BulkUpdatePerformers
    on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$BulkUpdatePerformers>>
  mutate$BulkUpdatePerformers(
    Options$Mutation$BulkUpdatePerformers options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$BulkUpdatePerformers>
  watchMutation$BulkUpdatePerformers(
    WatchOptions$Mutation$BulkUpdatePerformers options,
  ) => this.watchMutation(options);
}

class Mutation$BulkUpdatePerformers$HookResult {
  Mutation$BulkUpdatePerformers$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$BulkUpdatePerformers runMutation;

  final graphql.QueryResult<Mutation$BulkUpdatePerformers> result;
}

Mutation$BulkUpdatePerformers$HookResult useMutation$BulkUpdatePerformers([
  WidgetOptions$Mutation$BulkUpdatePerformers? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$BulkUpdatePerformers(),
  );
  return Mutation$BulkUpdatePerformers$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$BulkUpdatePerformers>
useWatchMutation$BulkUpdatePerformers(
  WatchOptions$Mutation$BulkUpdatePerformers options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$BulkUpdatePerformers
    extends graphql.MutationOptions<Mutation$BulkUpdatePerformers> {
  WidgetOptions$Mutation$BulkUpdatePerformers({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$BulkUpdatePerformers? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$BulkUpdatePerformers? onCompleted,
    graphql.OnMutationUpdate<Mutation$BulkUpdatePerformers>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$BulkUpdatePerformers(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationBulkUpdatePerformers,
         parserFn: _parserFn$Mutation$BulkUpdatePerformers,
       );

  final OnMutationCompleted$Mutation$BulkUpdatePerformers?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$BulkUpdatePerformers =
    graphql.MultiSourceResult<Mutation$BulkUpdatePerformers> Function(
      Variables$Mutation$BulkUpdatePerformers, {
      Object? optimisticResult,
      Mutation$BulkUpdatePerformers? typedOptimisticResult,
    });
typedef Builder$Mutation$BulkUpdatePerformers = widgets.Widget Function(
  RunMutation$Mutation$BulkUpdatePerformers,
  graphql.QueryResult<Mutation$BulkUpdatePerformers>?,
);

class Mutation$BulkUpdatePerformers$Widget
    extends graphql_flutter.Mutation<Mutation$BulkUpdatePerformers> {
  Mutation$BulkUpdatePerformers$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$BulkUpdatePerformers? options,
    required Builder$Mutation$BulkUpdatePerformers builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$BulkUpdatePerformers(),
         builder: (run, result) => builder(
           (variables, {optimisticResult, typedOptimisticResult}) => run(
             variables.toJson(),
             optimisticResult:
                 optimisticResult ?? typedOptimisticResult?.toJson(),
           ),
           result,
         ),
       );
}

class Mutation$BulkUpdatePerformers$bulkPerformerUpdate {
  Mutation$BulkUpdatePerformers$bulkPerformerUpdate({
    required this.id,
    this.$__typename = 'Performer',
  });

  factory Mutation$BulkUpdatePerformers$bulkPerformerUpdate.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Mutation$BulkUpdatePerformers$bulkPerformerUpdate(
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
    if (other is! Mutation$BulkUpdatePerformers$bulkPerformerUpdate ||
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

extension UtilityExtension$Mutation$BulkUpdatePerformers$bulkPerformerUpdate
    on Mutation$BulkUpdatePerformers$bulkPerformerUpdate {
  CopyWith$Mutation$BulkUpdatePerformers$bulkPerformerUpdate<
    Mutation$BulkUpdatePerformers$bulkPerformerUpdate
  >
  get copyWith => CopyWith$Mutation$BulkUpdatePerformers$bulkPerformerUpdate(
    this,
    (i) => i,
  );
}

abstract class CopyWith$Mutation$BulkUpdatePerformers$bulkPerformerUpdate<
  TRes
> {
  factory CopyWith$Mutation$BulkUpdatePerformers$bulkPerformerUpdate(
    Mutation$BulkUpdatePerformers$bulkPerformerUpdate instance,
    TRes Function(Mutation$BulkUpdatePerformers$bulkPerformerUpdate) then,
  ) = _CopyWithImpl$Mutation$BulkUpdatePerformers$bulkPerformerUpdate;

  factory CopyWith$Mutation$BulkUpdatePerformers$bulkPerformerUpdate.stub(
    TRes res,
  ) = _CopyWithStubImpl$Mutation$BulkUpdatePerformers$bulkPerformerUpdate;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Mutation$BulkUpdatePerformers$bulkPerformerUpdate<TRes>
    implements
        CopyWith$Mutation$BulkUpdatePerformers$bulkPerformerUpdate<TRes> {
  _CopyWithImpl$Mutation$BulkUpdatePerformers$bulkPerformerUpdate(
    this._instance,
    this._then,
  );

  final Mutation$BulkUpdatePerformers$bulkPerformerUpdate _instance;

  final TRes Function(Mutation$BulkUpdatePerformers$bulkPerformerUpdate) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Mutation$BulkUpdatePerformers$bulkPerformerUpdate(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Mutation$BulkUpdatePerformers$bulkPerformerUpdate<TRes>
    implements
        CopyWith$Mutation$BulkUpdatePerformers$bulkPerformerUpdate<TRes> {
  _CopyWithStubImpl$Mutation$BulkUpdatePerformers$bulkPerformerUpdate(
    this._res,
  );

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}

class Variables$Mutation$BulkUpdateStudios {
  factory Variables$Mutation$BulkUpdateStudios({
    required Input$BulkStudioUpdateInput input,
  }) => Variables$Mutation$BulkUpdateStudios._({r'input': input});

  Variables$Mutation$BulkUpdateStudios._(this._$data);

  factory Variables$Mutation$BulkUpdateStudios.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$BulkStudioUpdateInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$BulkUpdateStudios._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$BulkStudioUpdateInput get input =>
      (_$data['input'] as Input$BulkStudioUpdateInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$BulkUpdateStudios<
    Variables$Mutation$BulkUpdateStudios
  >
  get copyWith => CopyWith$Variables$Mutation$BulkUpdateStudios(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$BulkUpdateStudios ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$input = input;
    final lOther$input = other.input;
    if (l$input != lOther$input) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$input = input;
    return Object.hashAll([l$input]);
  }
}

abstract class CopyWith$Variables$Mutation$BulkUpdateStudios<TRes> {
  factory CopyWith$Variables$Mutation$BulkUpdateStudios(
    Variables$Mutation$BulkUpdateStudios instance,
    TRes Function(Variables$Mutation$BulkUpdateStudios) then,
  ) = _CopyWithImpl$Variables$Mutation$BulkUpdateStudios;

  factory CopyWith$Variables$Mutation$BulkUpdateStudios.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$BulkUpdateStudios;

  TRes call({Input$BulkStudioUpdateInput? input});
}

class _CopyWithImpl$Variables$Mutation$BulkUpdateStudios<TRes>
    implements CopyWith$Variables$Mutation$BulkUpdateStudios<TRes> {
  _CopyWithImpl$Variables$Mutation$BulkUpdateStudios(
    this._instance,
    this._then,
  );

  final Variables$Mutation$BulkUpdateStudios _instance;

  final TRes Function(Variables$Mutation$BulkUpdateStudios) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$BulkUpdateStudios._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$BulkStudioUpdateInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$BulkUpdateStudios<TRes>
    implements CopyWith$Variables$Mutation$BulkUpdateStudios<TRes> {
  _CopyWithStubImpl$Variables$Mutation$BulkUpdateStudios(this._res);

  TRes _res;

  call({Input$BulkStudioUpdateInput? input}) => _res;
}

class Mutation$BulkUpdateStudios {
  Mutation$BulkUpdateStudios({
    this.bulkStudioUpdate,
    this.$__typename = 'Mutation',
  });

  factory Mutation$BulkUpdateStudios.fromJson(Map<String, dynamic> json) {
    final l$bulkStudioUpdate = json['bulkStudioUpdate'];
    final l$$__typename = json['__typename'];
    return Mutation$BulkUpdateStudios(
      bulkStudioUpdate: (l$bulkStudioUpdate as List<dynamic>?)
          ?.map(
            (e) => Mutation$BulkUpdateStudios$bulkStudioUpdate.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Mutation$BulkUpdateStudios$bulkStudioUpdate>? bulkStudioUpdate;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$bulkStudioUpdate = bulkStudioUpdate;
    _resultData['bulkStudioUpdate'] = l$bulkStudioUpdate
        ?.map((e) => e.toJson())
        .toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$bulkStudioUpdate = bulkStudioUpdate;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$bulkStudioUpdate == null
          ? null
          : Object.hashAll(l$bulkStudioUpdate.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$BulkUpdateStudios ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$bulkStudioUpdate = bulkStudioUpdate;
    final lOther$bulkStudioUpdate = other.bulkStudioUpdate;
    if (l$bulkStudioUpdate != null && lOther$bulkStudioUpdate != null) {
      if (l$bulkStudioUpdate.length != lOther$bulkStudioUpdate.length) {
        return false;
      }
      for (int i = 0; i < l$bulkStudioUpdate.length; i++) {
        final l$bulkStudioUpdate$entry = l$bulkStudioUpdate[i];
        final lOther$bulkStudioUpdate$entry = lOther$bulkStudioUpdate[i];
        if (l$bulkStudioUpdate$entry != lOther$bulkStudioUpdate$entry) {
          return false;
        }
      }
    } else if (l$bulkStudioUpdate != lOther$bulkStudioUpdate) {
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

extension UtilityExtension$Mutation$BulkUpdateStudios
    on Mutation$BulkUpdateStudios {
  CopyWith$Mutation$BulkUpdateStudios<Mutation$BulkUpdateStudios>
  get copyWith => CopyWith$Mutation$BulkUpdateStudios(this, (i) => i);
}

abstract class CopyWith$Mutation$BulkUpdateStudios<TRes> {
  factory CopyWith$Mutation$BulkUpdateStudios(
    Mutation$BulkUpdateStudios instance,
    TRes Function(Mutation$BulkUpdateStudios) then,
  ) = _CopyWithImpl$Mutation$BulkUpdateStudios;

  factory CopyWith$Mutation$BulkUpdateStudios.stub(TRes res) =
      _CopyWithStubImpl$Mutation$BulkUpdateStudios;

  TRes call({
    List<Mutation$BulkUpdateStudios$bulkStudioUpdate>? bulkStudioUpdate,
    String? $__typename,
  });
  TRes bulkStudioUpdate(
    Iterable<Mutation$BulkUpdateStudios$bulkStudioUpdate>? Function(
      Iterable<
        CopyWith$Mutation$BulkUpdateStudios$bulkStudioUpdate<
          Mutation$BulkUpdateStudios$bulkStudioUpdate
        >
      >?,
    )
    _fn,
  );
}

class _CopyWithImpl$Mutation$BulkUpdateStudios<TRes>
    implements CopyWith$Mutation$BulkUpdateStudios<TRes> {
  _CopyWithImpl$Mutation$BulkUpdateStudios(this._instance, this._then);

  final Mutation$BulkUpdateStudios _instance;

  final TRes Function(Mutation$BulkUpdateStudios) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? bulkStudioUpdate = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$BulkUpdateStudios(
      bulkStudioUpdate: bulkStudioUpdate == _undefined
          ? _instance.bulkStudioUpdate
          : (bulkStudioUpdate
                as List<Mutation$BulkUpdateStudios$bulkStudioUpdate>?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes bulkStudioUpdate(
    Iterable<Mutation$BulkUpdateStudios$bulkStudioUpdate>? Function(
      Iterable<
        CopyWith$Mutation$BulkUpdateStudios$bulkStudioUpdate<
          Mutation$BulkUpdateStudios$bulkStudioUpdate
        >
      >?,
    )
    _fn,
  ) => call(
    bulkStudioUpdate: _fn(
      _instance.bulkStudioUpdate?.map(
        (e) =>
            CopyWith$Mutation$BulkUpdateStudios$bulkStudioUpdate(e, (i) => i),
      ),
    )?.toList(),
  );
}

class _CopyWithStubImpl$Mutation$BulkUpdateStudios<TRes>
    implements CopyWith$Mutation$BulkUpdateStudios<TRes> {
  _CopyWithStubImpl$Mutation$BulkUpdateStudios(this._res);

  TRes _res;

  call({
    List<Mutation$BulkUpdateStudios$bulkStudioUpdate>? bulkStudioUpdate,
    String? $__typename,
  }) => _res;

  bulkStudioUpdate(_fn) => _res;
}

const documentNodeMutationBulkUpdateStudios = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'BulkUpdateStudios'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'BulkStudioUpdateInput'),
            isNonNull: true,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'bulkStudioUpdate'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'input'),
                value: VariableNode(name: NameNode(value: 'input')),
              ),
            ],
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
  ],
);
Mutation$BulkUpdateStudios _parserFn$Mutation$BulkUpdateStudios(
  Map<String, dynamic> data,
) => Mutation$BulkUpdateStudios.fromJson(data);
typedef OnMutationCompleted$Mutation$BulkUpdateStudios =
    FutureOr<void> Function(Map<String, dynamic>?, Mutation$BulkUpdateStudios?);

class Options$Mutation$BulkUpdateStudios
    extends graphql.MutationOptions<Mutation$BulkUpdateStudios> {
  Options$Mutation$BulkUpdateStudios({
    String? operationName,
    required Variables$Mutation$BulkUpdateStudios variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$BulkUpdateStudios? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$BulkUpdateStudios? onCompleted,
    graphql.OnMutationUpdate<Mutation$BulkUpdateStudios>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$BulkUpdateStudios(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationBulkUpdateStudios,
         parserFn: _parserFn$Mutation$BulkUpdateStudios,
       );

  final OnMutationCompleted$Mutation$BulkUpdateStudios? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$BulkUpdateStudios
    extends graphql.WatchQueryOptions<Mutation$BulkUpdateStudios> {
  WatchOptions$Mutation$BulkUpdateStudios({
    String? operationName,
    required Variables$Mutation$BulkUpdateStudios variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$BulkUpdateStudios? typedOptimisticResult,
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
         document: documentNodeMutationBulkUpdateStudios,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$BulkUpdateStudios,
       );
}

extension ClientExtension$Mutation$BulkUpdateStudios on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$BulkUpdateStudios>>
  mutate$BulkUpdateStudios(Options$Mutation$BulkUpdateStudios options) async =>
      await this.mutate(options);

  graphql.ObservableQuery<Mutation$BulkUpdateStudios>
  watchMutation$BulkUpdateStudios(
    WatchOptions$Mutation$BulkUpdateStudios options,
  ) => this.watchMutation(options);
}

class Mutation$BulkUpdateStudios$HookResult {
  Mutation$BulkUpdateStudios$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$BulkUpdateStudios runMutation;

  final graphql.QueryResult<Mutation$BulkUpdateStudios> result;
}

Mutation$BulkUpdateStudios$HookResult useMutation$BulkUpdateStudios([
  WidgetOptions$Mutation$BulkUpdateStudios? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$BulkUpdateStudios(),
  );
  return Mutation$BulkUpdateStudios$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$BulkUpdateStudios>
useWatchMutation$BulkUpdateStudios(
  WatchOptions$Mutation$BulkUpdateStudios options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$BulkUpdateStudios
    extends graphql.MutationOptions<Mutation$BulkUpdateStudios> {
  WidgetOptions$Mutation$BulkUpdateStudios({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$BulkUpdateStudios? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$BulkUpdateStudios? onCompleted,
    graphql.OnMutationUpdate<Mutation$BulkUpdateStudios>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$BulkUpdateStudios(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationBulkUpdateStudios,
         parserFn: _parserFn$Mutation$BulkUpdateStudios,
       );

  final OnMutationCompleted$Mutation$BulkUpdateStudios? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$BulkUpdateStudios =
    graphql.MultiSourceResult<Mutation$BulkUpdateStudios> Function(
      Variables$Mutation$BulkUpdateStudios, {
      Object? optimisticResult,
      Mutation$BulkUpdateStudios? typedOptimisticResult,
    });
typedef Builder$Mutation$BulkUpdateStudios = widgets.Widget Function(
  RunMutation$Mutation$BulkUpdateStudios,
  graphql.QueryResult<Mutation$BulkUpdateStudios>?,
);

class Mutation$BulkUpdateStudios$Widget
    extends graphql_flutter.Mutation<Mutation$BulkUpdateStudios> {
  Mutation$BulkUpdateStudios$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$BulkUpdateStudios? options,
    required Builder$Mutation$BulkUpdateStudios builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$BulkUpdateStudios(),
         builder: (run, result) => builder(
           (variables, {optimisticResult, typedOptimisticResult}) => run(
             variables.toJson(),
             optimisticResult:
                 optimisticResult ?? typedOptimisticResult?.toJson(),
           ),
           result,
         ),
       );
}

class Mutation$BulkUpdateStudios$bulkStudioUpdate {
  Mutation$BulkUpdateStudios$bulkStudioUpdate({
    required this.id,
    this.$__typename = 'Studio',
  });

  factory Mutation$BulkUpdateStudios$bulkStudioUpdate.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Mutation$BulkUpdateStudios$bulkStudioUpdate(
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
    if (other is! Mutation$BulkUpdateStudios$bulkStudioUpdate ||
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

extension UtilityExtension$Mutation$BulkUpdateStudios$bulkStudioUpdate
    on Mutation$BulkUpdateStudios$bulkStudioUpdate {
  CopyWith$Mutation$BulkUpdateStudios$bulkStudioUpdate<
    Mutation$BulkUpdateStudios$bulkStudioUpdate
  >
  get copyWith =>
      CopyWith$Mutation$BulkUpdateStudios$bulkStudioUpdate(this, (i) => i);
}

abstract class CopyWith$Mutation$BulkUpdateStudios$bulkStudioUpdate<TRes> {
  factory CopyWith$Mutation$BulkUpdateStudios$bulkStudioUpdate(
    Mutation$BulkUpdateStudios$bulkStudioUpdate instance,
    TRes Function(Mutation$BulkUpdateStudios$bulkStudioUpdate) then,
  ) = _CopyWithImpl$Mutation$BulkUpdateStudios$bulkStudioUpdate;

  factory CopyWith$Mutation$BulkUpdateStudios$bulkStudioUpdate.stub(TRes res) =
      _CopyWithStubImpl$Mutation$BulkUpdateStudios$bulkStudioUpdate;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Mutation$BulkUpdateStudios$bulkStudioUpdate<TRes>
    implements CopyWith$Mutation$BulkUpdateStudios$bulkStudioUpdate<TRes> {
  _CopyWithImpl$Mutation$BulkUpdateStudios$bulkStudioUpdate(
    this._instance,
    this._then,
  );

  final Mutation$BulkUpdateStudios$bulkStudioUpdate _instance;

  final TRes Function(Mutation$BulkUpdateStudios$bulkStudioUpdate) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Mutation$BulkUpdateStudios$bulkStudioUpdate(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Mutation$BulkUpdateStudios$bulkStudioUpdate<TRes>
    implements CopyWith$Mutation$BulkUpdateStudios$bulkStudioUpdate<TRes> {
  _CopyWithStubImpl$Mutation$BulkUpdateStudios$bulkStudioUpdate(this._res);

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}

class Variables$Mutation$BulkUpdateTags {
  factory Variables$Mutation$BulkUpdateTags({
    required Input$BulkTagUpdateInput input,
  }) => Variables$Mutation$BulkUpdateTags._({r'input': input});

  Variables$Mutation$BulkUpdateTags._(this._$data);

  factory Variables$Mutation$BulkUpdateTags.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$BulkTagUpdateInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$BulkUpdateTags._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$BulkTagUpdateInput get input =>
      (_$data['input'] as Input$BulkTagUpdateInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$BulkUpdateTags<Variables$Mutation$BulkUpdateTags>
  get copyWith => CopyWith$Variables$Mutation$BulkUpdateTags(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$BulkUpdateTags ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$input = input;
    final lOther$input = other.input;
    if (l$input != lOther$input) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$input = input;
    return Object.hashAll([l$input]);
  }
}

abstract class CopyWith$Variables$Mutation$BulkUpdateTags<TRes> {
  factory CopyWith$Variables$Mutation$BulkUpdateTags(
    Variables$Mutation$BulkUpdateTags instance,
    TRes Function(Variables$Mutation$BulkUpdateTags) then,
  ) = _CopyWithImpl$Variables$Mutation$BulkUpdateTags;

  factory CopyWith$Variables$Mutation$BulkUpdateTags.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$BulkUpdateTags;

  TRes call({Input$BulkTagUpdateInput? input});
}

class _CopyWithImpl$Variables$Mutation$BulkUpdateTags<TRes>
    implements CopyWith$Variables$Mutation$BulkUpdateTags<TRes> {
  _CopyWithImpl$Variables$Mutation$BulkUpdateTags(this._instance, this._then);

  final Variables$Mutation$BulkUpdateTags _instance;

  final TRes Function(Variables$Mutation$BulkUpdateTags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$BulkUpdateTags._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$BulkTagUpdateInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$BulkUpdateTags<TRes>
    implements CopyWith$Variables$Mutation$BulkUpdateTags<TRes> {
  _CopyWithStubImpl$Variables$Mutation$BulkUpdateTags(this._res);

  TRes _res;

  call({Input$BulkTagUpdateInput? input}) => _res;
}

class Mutation$BulkUpdateTags {
  Mutation$BulkUpdateTags({this.bulkTagUpdate, this.$__typename = 'Mutation'});

  factory Mutation$BulkUpdateTags.fromJson(Map<String, dynamic> json) {
    final l$bulkTagUpdate = json['bulkTagUpdate'];
    final l$$__typename = json['__typename'];
    return Mutation$BulkUpdateTags(
      bulkTagUpdate: (l$bulkTagUpdate as List<dynamic>?)
          ?.map(
            (e) => Mutation$BulkUpdateTags$bulkTagUpdate.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Mutation$BulkUpdateTags$bulkTagUpdate>? bulkTagUpdate;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$bulkTagUpdate = bulkTagUpdate;
    _resultData['bulkTagUpdate'] = l$bulkTagUpdate
        ?.map((e) => e.toJson())
        .toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$bulkTagUpdate = bulkTagUpdate;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$bulkTagUpdate == null
          ? null
          : Object.hashAll(l$bulkTagUpdate.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$BulkUpdateTags || runtimeType != other.runtimeType) {
      return false;
    }
    final l$bulkTagUpdate = bulkTagUpdate;
    final lOther$bulkTagUpdate = other.bulkTagUpdate;
    if (l$bulkTagUpdate != null && lOther$bulkTagUpdate != null) {
      if (l$bulkTagUpdate.length != lOther$bulkTagUpdate.length) {
        return false;
      }
      for (int i = 0; i < l$bulkTagUpdate.length; i++) {
        final l$bulkTagUpdate$entry = l$bulkTagUpdate[i];
        final lOther$bulkTagUpdate$entry = lOther$bulkTagUpdate[i];
        if (l$bulkTagUpdate$entry != lOther$bulkTagUpdate$entry) {
          return false;
        }
      }
    } else if (l$bulkTagUpdate != lOther$bulkTagUpdate) {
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

extension UtilityExtension$Mutation$BulkUpdateTags on Mutation$BulkUpdateTags {
  CopyWith$Mutation$BulkUpdateTags<Mutation$BulkUpdateTags> get copyWith =>
      CopyWith$Mutation$BulkUpdateTags(this, (i) => i);
}

abstract class CopyWith$Mutation$BulkUpdateTags<TRes> {
  factory CopyWith$Mutation$BulkUpdateTags(
    Mutation$BulkUpdateTags instance,
    TRes Function(Mutation$BulkUpdateTags) then,
  ) = _CopyWithImpl$Mutation$BulkUpdateTags;

  factory CopyWith$Mutation$BulkUpdateTags.stub(TRes res) =
      _CopyWithStubImpl$Mutation$BulkUpdateTags;

  TRes call({
    List<Mutation$BulkUpdateTags$bulkTagUpdate>? bulkTagUpdate,
    String? $__typename,
  });
  TRes bulkTagUpdate(
    Iterable<Mutation$BulkUpdateTags$bulkTagUpdate>? Function(
      Iterable<
        CopyWith$Mutation$BulkUpdateTags$bulkTagUpdate<
          Mutation$BulkUpdateTags$bulkTagUpdate
        >
      >?,
    )
    _fn,
  );
}

class _CopyWithImpl$Mutation$BulkUpdateTags<TRes>
    implements CopyWith$Mutation$BulkUpdateTags<TRes> {
  _CopyWithImpl$Mutation$BulkUpdateTags(this._instance, this._then);

  final Mutation$BulkUpdateTags _instance;

  final TRes Function(Mutation$BulkUpdateTags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? bulkTagUpdate = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$BulkUpdateTags(
      bulkTagUpdate: bulkTagUpdate == _undefined
          ? _instance.bulkTagUpdate
          : (bulkTagUpdate as List<Mutation$BulkUpdateTags$bulkTagUpdate>?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes bulkTagUpdate(
    Iterable<Mutation$BulkUpdateTags$bulkTagUpdate>? Function(
      Iterable<
        CopyWith$Mutation$BulkUpdateTags$bulkTagUpdate<
          Mutation$BulkUpdateTags$bulkTagUpdate
        >
      >?,
    )
    _fn,
  ) => call(
    bulkTagUpdate: _fn(
      _instance.bulkTagUpdate?.map(
        (e) => CopyWith$Mutation$BulkUpdateTags$bulkTagUpdate(e, (i) => i),
      ),
    )?.toList(),
  );
}

class _CopyWithStubImpl$Mutation$BulkUpdateTags<TRes>
    implements CopyWith$Mutation$BulkUpdateTags<TRes> {
  _CopyWithStubImpl$Mutation$BulkUpdateTags(this._res);

  TRes _res;

  call({
    List<Mutation$BulkUpdateTags$bulkTagUpdate>? bulkTagUpdate,
    String? $__typename,
  }) => _res;

  bulkTagUpdate(_fn) => _res;
}

const documentNodeMutationBulkUpdateTags = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'BulkUpdateTags'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'BulkTagUpdateInput'),
            isNonNull: true,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'bulkTagUpdate'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'input'),
                value: VariableNode(name: NameNode(value: 'input')),
              ),
            ],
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
  ],
);
Mutation$BulkUpdateTags _parserFn$Mutation$BulkUpdateTags(
  Map<String, dynamic> data,
) => Mutation$BulkUpdateTags.fromJson(data);
typedef OnMutationCompleted$Mutation$BulkUpdateTags = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$BulkUpdateTags?,
);

class Options$Mutation$BulkUpdateTags
    extends graphql.MutationOptions<Mutation$BulkUpdateTags> {
  Options$Mutation$BulkUpdateTags({
    String? operationName,
    required Variables$Mutation$BulkUpdateTags variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$BulkUpdateTags? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$BulkUpdateTags? onCompleted,
    graphql.OnMutationUpdate<Mutation$BulkUpdateTags>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null ? null : _parserFn$Mutation$BulkUpdateTags(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationBulkUpdateTags,
         parserFn: _parserFn$Mutation$BulkUpdateTags,
       );

  final OnMutationCompleted$Mutation$BulkUpdateTags? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$BulkUpdateTags
    extends graphql.WatchQueryOptions<Mutation$BulkUpdateTags> {
  WatchOptions$Mutation$BulkUpdateTags({
    String? operationName,
    required Variables$Mutation$BulkUpdateTags variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$BulkUpdateTags? typedOptimisticResult,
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
         document: documentNodeMutationBulkUpdateTags,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$BulkUpdateTags,
       );
}

extension ClientExtension$Mutation$BulkUpdateTags on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$BulkUpdateTags>> mutate$BulkUpdateTags(
    Options$Mutation$BulkUpdateTags options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$BulkUpdateTags> watchMutation$BulkUpdateTags(
    WatchOptions$Mutation$BulkUpdateTags options,
  ) => this.watchMutation(options);
}

class Mutation$BulkUpdateTags$HookResult {
  Mutation$BulkUpdateTags$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$BulkUpdateTags runMutation;

  final graphql.QueryResult<Mutation$BulkUpdateTags> result;
}

Mutation$BulkUpdateTags$HookResult useMutation$BulkUpdateTags([
  WidgetOptions$Mutation$BulkUpdateTags? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$BulkUpdateTags(),
  );
  return Mutation$BulkUpdateTags$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$BulkUpdateTags>
useWatchMutation$BulkUpdateTags(WatchOptions$Mutation$BulkUpdateTags options) =>
    graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$BulkUpdateTags
    extends graphql.MutationOptions<Mutation$BulkUpdateTags> {
  WidgetOptions$Mutation$BulkUpdateTags({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$BulkUpdateTags? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$BulkUpdateTags? onCompleted,
    graphql.OnMutationUpdate<Mutation$BulkUpdateTags>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null ? null : _parserFn$Mutation$BulkUpdateTags(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationBulkUpdateTags,
         parserFn: _parserFn$Mutation$BulkUpdateTags,
       );

  final OnMutationCompleted$Mutation$BulkUpdateTags? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$BulkUpdateTags =
    graphql.MultiSourceResult<Mutation$BulkUpdateTags> Function(
      Variables$Mutation$BulkUpdateTags, {
      Object? optimisticResult,
      Mutation$BulkUpdateTags? typedOptimisticResult,
    });
typedef Builder$Mutation$BulkUpdateTags = widgets.Widget Function(
  RunMutation$Mutation$BulkUpdateTags,
  graphql.QueryResult<Mutation$BulkUpdateTags>?,
);

class Mutation$BulkUpdateTags$Widget
    extends graphql_flutter.Mutation<Mutation$BulkUpdateTags> {
  Mutation$BulkUpdateTags$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$BulkUpdateTags? options,
    required Builder$Mutation$BulkUpdateTags builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$BulkUpdateTags(),
         builder: (run, result) => builder(
           (variables, {optimisticResult, typedOptimisticResult}) => run(
             variables.toJson(),
             optimisticResult:
                 optimisticResult ?? typedOptimisticResult?.toJson(),
           ),
           result,
         ),
       );
}

class Mutation$BulkUpdateTags$bulkTagUpdate {
  Mutation$BulkUpdateTags$bulkTagUpdate({
    required this.id,
    this.$__typename = 'Tag',
  });

  factory Mutation$BulkUpdateTags$bulkTagUpdate.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Mutation$BulkUpdateTags$bulkTagUpdate(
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
    if (other is! Mutation$BulkUpdateTags$bulkTagUpdate ||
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

extension UtilityExtension$Mutation$BulkUpdateTags$bulkTagUpdate
    on Mutation$BulkUpdateTags$bulkTagUpdate {
  CopyWith$Mutation$BulkUpdateTags$bulkTagUpdate<
    Mutation$BulkUpdateTags$bulkTagUpdate
  >
  get copyWith =>
      CopyWith$Mutation$BulkUpdateTags$bulkTagUpdate(this, (i) => i);
}

abstract class CopyWith$Mutation$BulkUpdateTags$bulkTagUpdate<TRes> {
  factory CopyWith$Mutation$BulkUpdateTags$bulkTagUpdate(
    Mutation$BulkUpdateTags$bulkTagUpdate instance,
    TRes Function(Mutation$BulkUpdateTags$bulkTagUpdate) then,
  ) = _CopyWithImpl$Mutation$BulkUpdateTags$bulkTagUpdate;

  factory CopyWith$Mutation$BulkUpdateTags$bulkTagUpdate.stub(TRes res) =
      _CopyWithStubImpl$Mutation$BulkUpdateTags$bulkTagUpdate;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Mutation$BulkUpdateTags$bulkTagUpdate<TRes>
    implements CopyWith$Mutation$BulkUpdateTags$bulkTagUpdate<TRes> {
  _CopyWithImpl$Mutation$BulkUpdateTags$bulkTagUpdate(
    this._instance,
    this._then,
  );

  final Mutation$BulkUpdateTags$bulkTagUpdate _instance;

  final TRes Function(Mutation$BulkUpdateTags$bulkTagUpdate) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Mutation$BulkUpdateTags$bulkTagUpdate(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Mutation$BulkUpdateTags$bulkTagUpdate<TRes>
    implements CopyWith$Mutation$BulkUpdateTags$bulkTagUpdate<TRes> {
  _CopyWithStubImpl$Mutation$BulkUpdateTags$bulkTagUpdate(this._res);

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}

class Variables$Mutation$BulkUpdateGroups {
  factory Variables$Mutation$BulkUpdateGroups({
    required Input$BulkGroupUpdateInput input,
  }) => Variables$Mutation$BulkUpdateGroups._({r'input': input});

  Variables$Mutation$BulkUpdateGroups._(this._$data);

  factory Variables$Mutation$BulkUpdateGroups.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$BulkGroupUpdateInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$BulkUpdateGroups._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$BulkGroupUpdateInput get input =>
      (_$data['input'] as Input$BulkGroupUpdateInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$BulkUpdateGroups<
    Variables$Mutation$BulkUpdateGroups
  >
  get copyWith => CopyWith$Variables$Mutation$BulkUpdateGroups(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$BulkUpdateGroups ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$input = input;
    final lOther$input = other.input;
    if (l$input != lOther$input) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$input = input;
    return Object.hashAll([l$input]);
  }
}

abstract class CopyWith$Variables$Mutation$BulkUpdateGroups<TRes> {
  factory CopyWith$Variables$Mutation$BulkUpdateGroups(
    Variables$Mutation$BulkUpdateGroups instance,
    TRes Function(Variables$Mutation$BulkUpdateGroups) then,
  ) = _CopyWithImpl$Variables$Mutation$BulkUpdateGroups;

  factory CopyWith$Variables$Mutation$BulkUpdateGroups.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$BulkUpdateGroups;

  TRes call({Input$BulkGroupUpdateInput? input});
}

class _CopyWithImpl$Variables$Mutation$BulkUpdateGroups<TRes>
    implements CopyWith$Variables$Mutation$BulkUpdateGroups<TRes> {
  _CopyWithImpl$Variables$Mutation$BulkUpdateGroups(this._instance, this._then);

  final Variables$Mutation$BulkUpdateGroups _instance;

  final TRes Function(Variables$Mutation$BulkUpdateGroups) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$BulkUpdateGroups._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$BulkGroupUpdateInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$BulkUpdateGroups<TRes>
    implements CopyWith$Variables$Mutation$BulkUpdateGroups<TRes> {
  _CopyWithStubImpl$Variables$Mutation$BulkUpdateGroups(this._res);

  TRes _res;

  call({Input$BulkGroupUpdateInput? input}) => _res;
}

class Mutation$BulkUpdateGroups {
  Mutation$BulkUpdateGroups({
    this.bulkGroupUpdate,
    this.$__typename = 'Mutation',
  });

  factory Mutation$BulkUpdateGroups.fromJson(Map<String, dynamic> json) {
    final l$bulkGroupUpdate = json['bulkGroupUpdate'];
    final l$$__typename = json['__typename'];
    return Mutation$BulkUpdateGroups(
      bulkGroupUpdate: (l$bulkGroupUpdate as List<dynamic>?)
          ?.map(
            (e) => Mutation$BulkUpdateGroups$bulkGroupUpdate.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Mutation$BulkUpdateGroups$bulkGroupUpdate>? bulkGroupUpdate;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$bulkGroupUpdate = bulkGroupUpdate;
    _resultData['bulkGroupUpdate'] = l$bulkGroupUpdate
        ?.map((e) => e.toJson())
        .toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$bulkGroupUpdate = bulkGroupUpdate;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$bulkGroupUpdate == null
          ? null
          : Object.hashAll(l$bulkGroupUpdate.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$BulkUpdateGroups ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$bulkGroupUpdate = bulkGroupUpdate;
    final lOther$bulkGroupUpdate = other.bulkGroupUpdate;
    if (l$bulkGroupUpdate != null && lOther$bulkGroupUpdate != null) {
      if (l$bulkGroupUpdate.length != lOther$bulkGroupUpdate.length) {
        return false;
      }
      for (int i = 0; i < l$bulkGroupUpdate.length; i++) {
        final l$bulkGroupUpdate$entry = l$bulkGroupUpdate[i];
        final lOther$bulkGroupUpdate$entry = lOther$bulkGroupUpdate[i];
        if (l$bulkGroupUpdate$entry != lOther$bulkGroupUpdate$entry) {
          return false;
        }
      }
    } else if (l$bulkGroupUpdate != lOther$bulkGroupUpdate) {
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

extension UtilityExtension$Mutation$BulkUpdateGroups
    on Mutation$BulkUpdateGroups {
  CopyWith$Mutation$BulkUpdateGroups<Mutation$BulkUpdateGroups> get copyWith =>
      CopyWith$Mutation$BulkUpdateGroups(this, (i) => i);
}

abstract class CopyWith$Mutation$BulkUpdateGroups<TRes> {
  factory CopyWith$Mutation$BulkUpdateGroups(
    Mutation$BulkUpdateGroups instance,
    TRes Function(Mutation$BulkUpdateGroups) then,
  ) = _CopyWithImpl$Mutation$BulkUpdateGroups;

  factory CopyWith$Mutation$BulkUpdateGroups.stub(TRes res) =
      _CopyWithStubImpl$Mutation$BulkUpdateGroups;

  TRes call({
    List<Mutation$BulkUpdateGroups$bulkGroupUpdate>? bulkGroupUpdate,
    String? $__typename,
  });
  TRes bulkGroupUpdate(
    Iterable<Mutation$BulkUpdateGroups$bulkGroupUpdate>? Function(
      Iterable<
        CopyWith$Mutation$BulkUpdateGroups$bulkGroupUpdate<
          Mutation$BulkUpdateGroups$bulkGroupUpdate
        >
      >?,
    )
    _fn,
  );
}

class _CopyWithImpl$Mutation$BulkUpdateGroups<TRes>
    implements CopyWith$Mutation$BulkUpdateGroups<TRes> {
  _CopyWithImpl$Mutation$BulkUpdateGroups(this._instance, this._then);

  final Mutation$BulkUpdateGroups _instance;

  final TRes Function(Mutation$BulkUpdateGroups) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? bulkGroupUpdate = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$BulkUpdateGroups(
      bulkGroupUpdate: bulkGroupUpdate == _undefined
          ? _instance.bulkGroupUpdate
          : (bulkGroupUpdate
                as List<Mutation$BulkUpdateGroups$bulkGroupUpdate>?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes bulkGroupUpdate(
    Iterable<Mutation$BulkUpdateGroups$bulkGroupUpdate>? Function(
      Iterable<
        CopyWith$Mutation$BulkUpdateGroups$bulkGroupUpdate<
          Mutation$BulkUpdateGroups$bulkGroupUpdate
        >
      >?,
    )
    _fn,
  ) => call(
    bulkGroupUpdate: _fn(
      _instance.bulkGroupUpdate?.map(
        (e) => CopyWith$Mutation$BulkUpdateGroups$bulkGroupUpdate(e, (i) => i),
      ),
    )?.toList(),
  );
}

class _CopyWithStubImpl$Mutation$BulkUpdateGroups<TRes>
    implements CopyWith$Mutation$BulkUpdateGroups<TRes> {
  _CopyWithStubImpl$Mutation$BulkUpdateGroups(this._res);

  TRes _res;

  call({
    List<Mutation$BulkUpdateGroups$bulkGroupUpdate>? bulkGroupUpdate,
    String? $__typename,
  }) => _res;

  bulkGroupUpdate(_fn) => _res;
}

const documentNodeMutationBulkUpdateGroups = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'BulkUpdateGroups'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'BulkGroupUpdateInput'),
            isNonNull: true,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'bulkGroupUpdate'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'input'),
                value: VariableNode(name: NameNode(value: 'input')),
              ),
            ],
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
  ],
);
Mutation$BulkUpdateGroups _parserFn$Mutation$BulkUpdateGroups(
  Map<String, dynamic> data,
) => Mutation$BulkUpdateGroups.fromJson(data);
typedef OnMutationCompleted$Mutation$BulkUpdateGroups = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$BulkUpdateGroups?,
);

class Options$Mutation$BulkUpdateGroups
    extends graphql.MutationOptions<Mutation$BulkUpdateGroups> {
  Options$Mutation$BulkUpdateGroups({
    String? operationName,
    required Variables$Mutation$BulkUpdateGroups variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$BulkUpdateGroups? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$BulkUpdateGroups? onCompleted,
    graphql.OnMutationUpdate<Mutation$BulkUpdateGroups>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$BulkUpdateGroups(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationBulkUpdateGroups,
         parserFn: _parserFn$Mutation$BulkUpdateGroups,
       );

  final OnMutationCompleted$Mutation$BulkUpdateGroups? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$BulkUpdateGroups
    extends graphql.WatchQueryOptions<Mutation$BulkUpdateGroups> {
  WatchOptions$Mutation$BulkUpdateGroups({
    String? operationName,
    required Variables$Mutation$BulkUpdateGroups variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$BulkUpdateGroups? typedOptimisticResult,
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
         document: documentNodeMutationBulkUpdateGroups,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$BulkUpdateGroups,
       );
}

extension ClientExtension$Mutation$BulkUpdateGroups on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$BulkUpdateGroups>>
  mutate$BulkUpdateGroups(Options$Mutation$BulkUpdateGroups options) async =>
      await this.mutate(options);

  graphql.ObservableQuery<Mutation$BulkUpdateGroups>
  watchMutation$BulkUpdateGroups(
    WatchOptions$Mutation$BulkUpdateGroups options,
  ) => this.watchMutation(options);
}

class Mutation$BulkUpdateGroups$HookResult {
  Mutation$BulkUpdateGroups$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$BulkUpdateGroups runMutation;

  final graphql.QueryResult<Mutation$BulkUpdateGroups> result;
}

Mutation$BulkUpdateGroups$HookResult useMutation$BulkUpdateGroups([
  WidgetOptions$Mutation$BulkUpdateGroups? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$BulkUpdateGroups(),
  );
  return Mutation$BulkUpdateGroups$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$BulkUpdateGroups>
useWatchMutation$BulkUpdateGroups(
  WatchOptions$Mutation$BulkUpdateGroups options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$BulkUpdateGroups
    extends graphql.MutationOptions<Mutation$BulkUpdateGroups> {
  WidgetOptions$Mutation$BulkUpdateGroups({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$BulkUpdateGroups? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$BulkUpdateGroups? onCompleted,
    graphql.OnMutationUpdate<Mutation$BulkUpdateGroups>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$BulkUpdateGroups(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationBulkUpdateGroups,
         parserFn: _parserFn$Mutation$BulkUpdateGroups,
       );

  final OnMutationCompleted$Mutation$BulkUpdateGroups? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$BulkUpdateGroups =
    graphql.MultiSourceResult<Mutation$BulkUpdateGroups> Function(
      Variables$Mutation$BulkUpdateGroups, {
      Object? optimisticResult,
      Mutation$BulkUpdateGroups? typedOptimisticResult,
    });
typedef Builder$Mutation$BulkUpdateGroups = widgets.Widget Function(
  RunMutation$Mutation$BulkUpdateGroups,
  graphql.QueryResult<Mutation$BulkUpdateGroups>?,
);

class Mutation$BulkUpdateGroups$Widget
    extends graphql_flutter.Mutation<Mutation$BulkUpdateGroups> {
  Mutation$BulkUpdateGroups$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$BulkUpdateGroups? options,
    required Builder$Mutation$BulkUpdateGroups builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$BulkUpdateGroups(),
         builder: (run, result) => builder(
           (variables, {optimisticResult, typedOptimisticResult}) => run(
             variables.toJson(),
             optimisticResult:
                 optimisticResult ?? typedOptimisticResult?.toJson(),
           ),
           result,
         ),
       );
}

class Mutation$BulkUpdateGroups$bulkGroupUpdate {
  Mutation$BulkUpdateGroups$bulkGroupUpdate({
    required this.id,
    this.$__typename = 'Group',
  });

  factory Mutation$BulkUpdateGroups$bulkGroupUpdate.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Mutation$BulkUpdateGroups$bulkGroupUpdate(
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
    if (other is! Mutation$BulkUpdateGroups$bulkGroupUpdate ||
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

extension UtilityExtension$Mutation$BulkUpdateGroups$bulkGroupUpdate
    on Mutation$BulkUpdateGroups$bulkGroupUpdate {
  CopyWith$Mutation$BulkUpdateGroups$bulkGroupUpdate<
    Mutation$BulkUpdateGroups$bulkGroupUpdate
  >
  get copyWith =>
      CopyWith$Mutation$BulkUpdateGroups$bulkGroupUpdate(this, (i) => i);
}

abstract class CopyWith$Mutation$BulkUpdateGroups$bulkGroupUpdate<TRes> {
  factory CopyWith$Mutation$BulkUpdateGroups$bulkGroupUpdate(
    Mutation$BulkUpdateGroups$bulkGroupUpdate instance,
    TRes Function(Mutation$BulkUpdateGroups$bulkGroupUpdate) then,
  ) = _CopyWithImpl$Mutation$BulkUpdateGroups$bulkGroupUpdate;

  factory CopyWith$Mutation$BulkUpdateGroups$bulkGroupUpdate.stub(TRes res) =
      _CopyWithStubImpl$Mutation$BulkUpdateGroups$bulkGroupUpdate;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Mutation$BulkUpdateGroups$bulkGroupUpdate<TRes>
    implements CopyWith$Mutation$BulkUpdateGroups$bulkGroupUpdate<TRes> {
  _CopyWithImpl$Mutation$BulkUpdateGroups$bulkGroupUpdate(
    this._instance,
    this._then,
  );

  final Mutation$BulkUpdateGroups$bulkGroupUpdate _instance;

  final TRes Function(Mutation$BulkUpdateGroups$bulkGroupUpdate) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Mutation$BulkUpdateGroups$bulkGroupUpdate(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Mutation$BulkUpdateGroups$bulkGroupUpdate<TRes>
    implements CopyWith$Mutation$BulkUpdateGroups$bulkGroupUpdate<TRes> {
  _CopyWithStubImpl$Mutation$BulkUpdateGroups$bulkGroupUpdate(this._res);

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}

class Variables$Mutation$BulkDestroyScenes {
  factory Variables$Mutation$BulkDestroyScenes({
    required Input$ScenesDestroyInput input,
  }) => Variables$Mutation$BulkDestroyScenes._({r'input': input});

  Variables$Mutation$BulkDestroyScenes._(this._$data);

  factory Variables$Mutation$BulkDestroyScenes.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$ScenesDestroyInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$BulkDestroyScenes._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$ScenesDestroyInput get input =>
      (_$data['input'] as Input$ScenesDestroyInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$BulkDestroyScenes<
    Variables$Mutation$BulkDestroyScenes
  >
  get copyWith => CopyWith$Variables$Mutation$BulkDestroyScenes(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$BulkDestroyScenes ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$input = input;
    final lOther$input = other.input;
    if (l$input != lOther$input) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$input = input;
    return Object.hashAll([l$input]);
  }
}

abstract class CopyWith$Variables$Mutation$BulkDestroyScenes<TRes> {
  factory CopyWith$Variables$Mutation$BulkDestroyScenes(
    Variables$Mutation$BulkDestroyScenes instance,
    TRes Function(Variables$Mutation$BulkDestroyScenes) then,
  ) = _CopyWithImpl$Variables$Mutation$BulkDestroyScenes;

  factory CopyWith$Variables$Mutation$BulkDestroyScenes.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$BulkDestroyScenes;

  TRes call({Input$ScenesDestroyInput? input});
}

class _CopyWithImpl$Variables$Mutation$BulkDestroyScenes<TRes>
    implements CopyWith$Variables$Mutation$BulkDestroyScenes<TRes> {
  _CopyWithImpl$Variables$Mutation$BulkDestroyScenes(
    this._instance,
    this._then,
  );

  final Variables$Mutation$BulkDestroyScenes _instance;

  final TRes Function(Variables$Mutation$BulkDestroyScenes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$BulkDestroyScenes._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$ScenesDestroyInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$BulkDestroyScenes<TRes>
    implements CopyWith$Variables$Mutation$BulkDestroyScenes<TRes> {
  _CopyWithStubImpl$Variables$Mutation$BulkDestroyScenes(this._res);

  TRes _res;

  call({Input$ScenesDestroyInput? input}) => _res;
}

class Mutation$BulkDestroyScenes {
  Mutation$BulkDestroyScenes({
    required this.scenesDestroy,
    this.$__typename = 'Mutation',
  });

  factory Mutation$BulkDestroyScenes.fromJson(Map<String, dynamic> json) {
    final l$scenesDestroy = json['scenesDestroy'];
    final l$$__typename = json['__typename'];
    return Mutation$BulkDestroyScenes(
      scenesDestroy: (l$scenesDestroy as bool),
      $__typename: (l$$__typename as String),
    );
  }

  final bool scenesDestroy;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$scenesDestroy = scenesDestroy;
    _resultData['scenesDestroy'] = l$scenesDestroy;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$scenesDestroy = scenesDestroy;
    final l$$__typename = $__typename;
    return Object.hashAll([l$scenesDestroy, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$BulkDestroyScenes ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$scenesDestroy = scenesDestroy;
    final lOther$scenesDestroy = other.scenesDestroy;
    if (l$scenesDestroy != lOther$scenesDestroy) {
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

extension UtilityExtension$Mutation$BulkDestroyScenes
    on Mutation$BulkDestroyScenes {
  CopyWith$Mutation$BulkDestroyScenes<Mutation$BulkDestroyScenes>
  get copyWith => CopyWith$Mutation$BulkDestroyScenes(this, (i) => i);
}

abstract class CopyWith$Mutation$BulkDestroyScenes<TRes> {
  factory CopyWith$Mutation$BulkDestroyScenes(
    Mutation$BulkDestroyScenes instance,
    TRes Function(Mutation$BulkDestroyScenes) then,
  ) = _CopyWithImpl$Mutation$BulkDestroyScenes;

  factory CopyWith$Mutation$BulkDestroyScenes.stub(TRes res) =
      _CopyWithStubImpl$Mutation$BulkDestroyScenes;

  TRes call({bool? scenesDestroy, String? $__typename});
}

class _CopyWithImpl$Mutation$BulkDestroyScenes<TRes>
    implements CopyWith$Mutation$BulkDestroyScenes<TRes> {
  _CopyWithImpl$Mutation$BulkDestroyScenes(this._instance, this._then);

  final Mutation$BulkDestroyScenes _instance;

  final TRes Function(Mutation$BulkDestroyScenes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? scenesDestroy = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$BulkDestroyScenes(
      scenesDestroy: scenesDestroy == _undefined || scenesDestroy == null
          ? _instance.scenesDestroy
          : (scenesDestroy as bool),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Mutation$BulkDestroyScenes<TRes>
    implements CopyWith$Mutation$BulkDestroyScenes<TRes> {
  _CopyWithStubImpl$Mutation$BulkDestroyScenes(this._res);

  TRes _res;

  call({bool? scenesDestroy, String? $__typename}) => _res;
}

const documentNodeMutationBulkDestroyScenes = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'BulkDestroyScenes'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'ScenesDestroyInput'),
            isNonNull: true,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'scenesDestroy'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'input'),
                value: VariableNode(name: NameNode(value: 'input')),
              ),
            ],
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
  ],
);
Mutation$BulkDestroyScenes _parserFn$Mutation$BulkDestroyScenes(
  Map<String, dynamic> data,
) => Mutation$BulkDestroyScenes.fromJson(data);
typedef OnMutationCompleted$Mutation$BulkDestroyScenes =
    FutureOr<void> Function(Map<String, dynamic>?, Mutation$BulkDestroyScenes?);

class Options$Mutation$BulkDestroyScenes
    extends graphql.MutationOptions<Mutation$BulkDestroyScenes> {
  Options$Mutation$BulkDestroyScenes({
    String? operationName,
    required Variables$Mutation$BulkDestroyScenes variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$BulkDestroyScenes? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$BulkDestroyScenes? onCompleted,
    graphql.OnMutationUpdate<Mutation$BulkDestroyScenes>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$BulkDestroyScenes(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationBulkDestroyScenes,
         parserFn: _parserFn$Mutation$BulkDestroyScenes,
       );

  final OnMutationCompleted$Mutation$BulkDestroyScenes? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$BulkDestroyScenes
    extends graphql.WatchQueryOptions<Mutation$BulkDestroyScenes> {
  WatchOptions$Mutation$BulkDestroyScenes({
    String? operationName,
    required Variables$Mutation$BulkDestroyScenes variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$BulkDestroyScenes? typedOptimisticResult,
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
         document: documentNodeMutationBulkDestroyScenes,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$BulkDestroyScenes,
       );
}

extension ClientExtension$Mutation$BulkDestroyScenes on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$BulkDestroyScenes>>
  mutate$BulkDestroyScenes(Options$Mutation$BulkDestroyScenes options) async =>
      await this.mutate(options);

  graphql.ObservableQuery<Mutation$BulkDestroyScenes>
  watchMutation$BulkDestroyScenes(
    WatchOptions$Mutation$BulkDestroyScenes options,
  ) => this.watchMutation(options);
}

class Mutation$BulkDestroyScenes$HookResult {
  Mutation$BulkDestroyScenes$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$BulkDestroyScenes runMutation;

  final graphql.QueryResult<Mutation$BulkDestroyScenes> result;
}

Mutation$BulkDestroyScenes$HookResult useMutation$BulkDestroyScenes([
  WidgetOptions$Mutation$BulkDestroyScenes? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$BulkDestroyScenes(),
  );
  return Mutation$BulkDestroyScenes$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$BulkDestroyScenes>
useWatchMutation$BulkDestroyScenes(
  WatchOptions$Mutation$BulkDestroyScenes options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$BulkDestroyScenes
    extends graphql.MutationOptions<Mutation$BulkDestroyScenes> {
  WidgetOptions$Mutation$BulkDestroyScenes({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$BulkDestroyScenes? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$BulkDestroyScenes? onCompleted,
    graphql.OnMutationUpdate<Mutation$BulkDestroyScenes>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$BulkDestroyScenes(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationBulkDestroyScenes,
         parserFn: _parserFn$Mutation$BulkDestroyScenes,
       );

  final OnMutationCompleted$Mutation$BulkDestroyScenes? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$BulkDestroyScenes =
    graphql.MultiSourceResult<Mutation$BulkDestroyScenes> Function(
      Variables$Mutation$BulkDestroyScenes, {
      Object? optimisticResult,
      Mutation$BulkDestroyScenes? typedOptimisticResult,
    });
typedef Builder$Mutation$BulkDestroyScenes = widgets.Widget Function(
  RunMutation$Mutation$BulkDestroyScenes,
  graphql.QueryResult<Mutation$BulkDestroyScenes>?,
);

class Mutation$BulkDestroyScenes$Widget
    extends graphql_flutter.Mutation<Mutation$BulkDestroyScenes> {
  Mutation$BulkDestroyScenes$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$BulkDestroyScenes? options,
    required Builder$Mutation$BulkDestroyScenes builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$BulkDestroyScenes(),
         builder: (run, result) => builder(
           (variables, {optimisticResult, typedOptimisticResult}) => run(
             variables.toJson(),
             optimisticResult:
                 optimisticResult ?? typedOptimisticResult?.toJson(),
           ),
           result,
         ),
       );
}

class Variables$Mutation$BulkDestroyImages {
  factory Variables$Mutation$BulkDestroyImages({
    required Input$ImagesDestroyInput input,
  }) => Variables$Mutation$BulkDestroyImages._({r'input': input});

  Variables$Mutation$BulkDestroyImages._(this._$data);

  factory Variables$Mutation$BulkDestroyImages.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$ImagesDestroyInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$BulkDestroyImages._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$ImagesDestroyInput get input =>
      (_$data['input'] as Input$ImagesDestroyInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$BulkDestroyImages<
    Variables$Mutation$BulkDestroyImages
  >
  get copyWith => CopyWith$Variables$Mutation$BulkDestroyImages(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$BulkDestroyImages ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$input = input;
    final lOther$input = other.input;
    if (l$input != lOther$input) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$input = input;
    return Object.hashAll([l$input]);
  }
}

abstract class CopyWith$Variables$Mutation$BulkDestroyImages<TRes> {
  factory CopyWith$Variables$Mutation$BulkDestroyImages(
    Variables$Mutation$BulkDestroyImages instance,
    TRes Function(Variables$Mutation$BulkDestroyImages) then,
  ) = _CopyWithImpl$Variables$Mutation$BulkDestroyImages;

  factory CopyWith$Variables$Mutation$BulkDestroyImages.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$BulkDestroyImages;

  TRes call({Input$ImagesDestroyInput? input});
}

class _CopyWithImpl$Variables$Mutation$BulkDestroyImages<TRes>
    implements CopyWith$Variables$Mutation$BulkDestroyImages<TRes> {
  _CopyWithImpl$Variables$Mutation$BulkDestroyImages(
    this._instance,
    this._then,
  );

  final Variables$Mutation$BulkDestroyImages _instance;

  final TRes Function(Variables$Mutation$BulkDestroyImages) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$BulkDestroyImages._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$ImagesDestroyInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$BulkDestroyImages<TRes>
    implements CopyWith$Variables$Mutation$BulkDestroyImages<TRes> {
  _CopyWithStubImpl$Variables$Mutation$BulkDestroyImages(this._res);

  TRes _res;

  call({Input$ImagesDestroyInput? input}) => _res;
}

class Mutation$BulkDestroyImages {
  Mutation$BulkDestroyImages({
    required this.imagesDestroy,
    this.$__typename = 'Mutation',
  });

  factory Mutation$BulkDestroyImages.fromJson(Map<String, dynamic> json) {
    final l$imagesDestroy = json['imagesDestroy'];
    final l$$__typename = json['__typename'];
    return Mutation$BulkDestroyImages(
      imagesDestroy: (l$imagesDestroy as bool),
      $__typename: (l$$__typename as String),
    );
  }

  final bool imagesDestroy;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$imagesDestroy = imagesDestroy;
    _resultData['imagesDestroy'] = l$imagesDestroy;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$imagesDestroy = imagesDestroy;
    final l$$__typename = $__typename;
    return Object.hashAll([l$imagesDestroy, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$BulkDestroyImages ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$imagesDestroy = imagesDestroy;
    final lOther$imagesDestroy = other.imagesDestroy;
    if (l$imagesDestroy != lOther$imagesDestroy) {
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

extension UtilityExtension$Mutation$BulkDestroyImages
    on Mutation$BulkDestroyImages {
  CopyWith$Mutation$BulkDestroyImages<Mutation$BulkDestroyImages>
  get copyWith => CopyWith$Mutation$BulkDestroyImages(this, (i) => i);
}

abstract class CopyWith$Mutation$BulkDestroyImages<TRes> {
  factory CopyWith$Mutation$BulkDestroyImages(
    Mutation$BulkDestroyImages instance,
    TRes Function(Mutation$BulkDestroyImages) then,
  ) = _CopyWithImpl$Mutation$BulkDestroyImages;

  factory CopyWith$Mutation$BulkDestroyImages.stub(TRes res) =
      _CopyWithStubImpl$Mutation$BulkDestroyImages;

  TRes call({bool? imagesDestroy, String? $__typename});
}

class _CopyWithImpl$Mutation$BulkDestroyImages<TRes>
    implements CopyWith$Mutation$BulkDestroyImages<TRes> {
  _CopyWithImpl$Mutation$BulkDestroyImages(this._instance, this._then);

  final Mutation$BulkDestroyImages _instance;

  final TRes Function(Mutation$BulkDestroyImages) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? imagesDestroy = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$BulkDestroyImages(
      imagesDestroy: imagesDestroy == _undefined || imagesDestroy == null
          ? _instance.imagesDestroy
          : (imagesDestroy as bool),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Mutation$BulkDestroyImages<TRes>
    implements CopyWith$Mutation$BulkDestroyImages<TRes> {
  _CopyWithStubImpl$Mutation$BulkDestroyImages(this._res);

  TRes _res;

  call({bool? imagesDestroy, String? $__typename}) => _res;
}

const documentNodeMutationBulkDestroyImages = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'BulkDestroyImages'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'ImagesDestroyInput'),
            isNonNull: true,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'imagesDestroy'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'input'),
                value: VariableNode(name: NameNode(value: 'input')),
              ),
            ],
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
  ],
);
Mutation$BulkDestroyImages _parserFn$Mutation$BulkDestroyImages(
  Map<String, dynamic> data,
) => Mutation$BulkDestroyImages.fromJson(data);
typedef OnMutationCompleted$Mutation$BulkDestroyImages =
    FutureOr<void> Function(Map<String, dynamic>?, Mutation$BulkDestroyImages?);

class Options$Mutation$BulkDestroyImages
    extends graphql.MutationOptions<Mutation$BulkDestroyImages> {
  Options$Mutation$BulkDestroyImages({
    String? operationName,
    required Variables$Mutation$BulkDestroyImages variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$BulkDestroyImages? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$BulkDestroyImages? onCompleted,
    graphql.OnMutationUpdate<Mutation$BulkDestroyImages>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$BulkDestroyImages(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationBulkDestroyImages,
         parserFn: _parserFn$Mutation$BulkDestroyImages,
       );

  final OnMutationCompleted$Mutation$BulkDestroyImages? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$BulkDestroyImages
    extends graphql.WatchQueryOptions<Mutation$BulkDestroyImages> {
  WatchOptions$Mutation$BulkDestroyImages({
    String? operationName,
    required Variables$Mutation$BulkDestroyImages variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$BulkDestroyImages? typedOptimisticResult,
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
         document: documentNodeMutationBulkDestroyImages,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$BulkDestroyImages,
       );
}

extension ClientExtension$Mutation$BulkDestroyImages on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$BulkDestroyImages>>
  mutate$BulkDestroyImages(Options$Mutation$BulkDestroyImages options) async =>
      await this.mutate(options);

  graphql.ObservableQuery<Mutation$BulkDestroyImages>
  watchMutation$BulkDestroyImages(
    WatchOptions$Mutation$BulkDestroyImages options,
  ) => this.watchMutation(options);
}

class Mutation$BulkDestroyImages$HookResult {
  Mutation$BulkDestroyImages$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$BulkDestroyImages runMutation;

  final graphql.QueryResult<Mutation$BulkDestroyImages> result;
}

Mutation$BulkDestroyImages$HookResult useMutation$BulkDestroyImages([
  WidgetOptions$Mutation$BulkDestroyImages? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$BulkDestroyImages(),
  );
  return Mutation$BulkDestroyImages$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$BulkDestroyImages>
useWatchMutation$BulkDestroyImages(
  WatchOptions$Mutation$BulkDestroyImages options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$BulkDestroyImages
    extends graphql.MutationOptions<Mutation$BulkDestroyImages> {
  WidgetOptions$Mutation$BulkDestroyImages({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$BulkDestroyImages? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$BulkDestroyImages? onCompleted,
    graphql.OnMutationUpdate<Mutation$BulkDestroyImages>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$BulkDestroyImages(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationBulkDestroyImages,
         parserFn: _parserFn$Mutation$BulkDestroyImages,
       );

  final OnMutationCompleted$Mutation$BulkDestroyImages? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$BulkDestroyImages =
    graphql.MultiSourceResult<Mutation$BulkDestroyImages> Function(
      Variables$Mutation$BulkDestroyImages, {
      Object? optimisticResult,
      Mutation$BulkDestroyImages? typedOptimisticResult,
    });
typedef Builder$Mutation$BulkDestroyImages = widgets.Widget Function(
  RunMutation$Mutation$BulkDestroyImages,
  graphql.QueryResult<Mutation$BulkDestroyImages>?,
);

class Mutation$BulkDestroyImages$Widget
    extends graphql_flutter.Mutation<Mutation$BulkDestroyImages> {
  Mutation$BulkDestroyImages$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$BulkDestroyImages? options,
    required Builder$Mutation$BulkDestroyImages builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$BulkDestroyImages(),
         builder: (run, result) => builder(
           (variables, {optimisticResult, typedOptimisticResult}) => run(
             variables.toJson(),
             optimisticResult:
                 optimisticResult ?? typedOptimisticResult?.toJson(),
           ),
           result,
         ),
       );
}

class Variables$Mutation$BulkDestroyGalleries {
  factory Variables$Mutation$BulkDestroyGalleries({
    required Input$GalleryDestroyInput input,
  }) => Variables$Mutation$BulkDestroyGalleries._({r'input': input});

  Variables$Mutation$BulkDestroyGalleries._(this._$data);

  factory Variables$Mutation$BulkDestroyGalleries.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$GalleryDestroyInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$BulkDestroyGalleries._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$GalleryDestroyInput get input =>
      (_$data['input'] as Input$GalleryDestroyInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$BulkDestroyGalleries<
    Variables$Mutation$BulkDestroyGalleries
  >
  get copyWith =>
      CopyWith$Variables$Mutation$BulkDestroyGalleries(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$BulkDestroyGalleries ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$input = input;
    final lOther$input = other.input;
    if (l$input != lOther$input) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$input = input;
    return Object.hashAll([l$input]);
  }
}

abstract class CopyWith$Variables$Mutation$BulkDestroyGalleries<TRes> {
  factory CopyWith$Variables$Mutation$BulkDestroyGalleries(
    Variables$Mutation$BulkDestroyGalleries instance,
    TRes Function(Variables$Mutation$BulkDestroyGalleries) then,
  ) = _CopyWithImpl$Variables$Mutation$BulkDestroyGalleries;

  factory CopyWith$Variables$Mutation$BulkDestroyGalleries.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$BulkDestroyGalleries;

  TRes call({Input$GalleryDestroyInput? input});
}

class _CopyWithImpl$Variables$Mutation$BulkDestroyGalleries<TRes>
    implements CopyWith$Variables$Mutation$BulkDestroyGalleries<TRes> {
  _CopyWithImpl$Variables$Mutation$BulkDestroyGalleries(
    this._instance,
    this._then,
  );

  final Variables$Mutation$BulkDestroyGalleries _instance;

  final TRes Function(Variables$Mutation$BulkDestroyGalleries) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$BulkDestroyGalleries._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$GalleryDestroyInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$BulkDestroyGalleries<TRes>
    implements CopyWith$Variables$Mutation$BulkDestroyGalleries<TRes> {
  _CopyWithStubImpl$Variables$Mutation$BulkDestroyGalleries(this._res);

  TRes _res;

  call({Input$GalleryDestroyInput? input}) => _res;
}

class Mutation$BulkDestroyGalleries {
  Mutation$BulkDestroyGalleries({
    required this.galleryDestroy,
    this.$__typename = 'Mutation',
  });

  factory Mutation$BulkDestroyGalleries.fromJson(Map<String, dynamic> json) {
    final l$galleryDestroy = json['galleryDestroy'];
    final l$$__typename = json['__typename'];
    return Mutation$BulkDestroyGalleries(
      galleryDestroy: (l$galleryDestroy as bool),
      $__typename: (l$$__typename as String),
    );
  }

  final bool galleryDestroy;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$galleryDestroy = galleryDestroy;
    _resultData['galleryDestroy'] = l$galleryDestroy;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$galleryDestroy = galleryDestroy;
    final l$$__typename = $__typename;
    return Object.hashAll([l$galleryDestroy, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$BulkDestroyGalleries ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$galleryDestroy = galleryDestroy;
    final lOther$galleryDestroy = other.galleryDestroy;
    if (l$galleryDestroy != lOther$galleryDestroy) {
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

extension UtilityExtension$Mutation$BulkDestroyGalleries
    on Mutation$BulkDestroyGalleries {
  CopyWith$Mutation$BulkDestroyGalleries<Mutation$BulkDestroyGalleries>
  get copyWith => CopyWith$Mutation$BulkDestroyGalleries(this, (i) => i);
}

abstract class CopyWith$Mutation$BulkDestroyGalleries<TRes> {
  factory CopyWith$Mutation$BulkDestroyGalleries(
    Mutation$BulkDestroyGalleries instance,
    TRes Function(Mutation$BulkDestroyGalleries) then,
  ) = _CopyWithImpl$Mutation$BulkDestroyGalleries;

  factory CopyWith$Mutation$BulkDestroyGalleries.stub(TRes res) =
      _CopyWithStubImpl$Mutation$BulkDestroyGalleries;

  TRes call({bool? galleryDestroy, String? $__typename});
}

class _CopyWithImpl$Mutation$BulkDestroyGalleries<TRes>
    implements CopyWith$Mutation$BulkDestroyGalleries<TRes> {
  _CopyWithImpl$Mutation$BulkDestroyGalleries(this._instance, this._then);

  final Mutation$BulkDestroyGalleries _instance;

  final TRes Function(Mutation$BulkDestroyGalleries) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? galleryDestroy = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$BulkDestroyGalleries(
      galleryDestroy: galleryDestroy == _undefined || galleryDestroy == null
          ? _instance.galleryDestroy
          : (galleryDestroy as bool),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Mutation$BulkDestroyGalleries<TRes>
    implements CopyWith$Mutation$BulkDestroyGalleries<TRes> {
  _CopyWithStubImpl$Mutation$BulkDestroyGalleries(this._res);

  TRes _res;

  call({bool? galleryDestroy, String? $__typename}) => _res;
}

const documentNodeMutationBulkDestroyGalleries = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'BulkDestroyGalleries'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'GalleryDestroyInput'),
            isNonNull: true,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'galleryDestroy'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'input'),
                value: VariableNode(name: NameNode(value: 'input')),
              ),
            ],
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
  ],
);
Mutation$BulkDestroyGalleries _parserFn$Mutation$BulkDestroyGalleries(
  Map<String, dynamic> data,
) => Mutation$BulkDestroyGalleries.fromJson(data);
typedef OnMutationCompleted$Mutation$BulkDestroyGalleries =
    FutureOr<void> Function(
      Map<String, dynamic>?,
      Mutation$BulkDestroyGalleries?,
    );

class Options$Mutation$BulkDestroyGalleries
    extends graphql.MutationOptions<Mutation$BulkDestroyGalleries> {
  Options$Mutation$BulkDestroyGalleries({
    String? operationName,
    required Variables$Mutation$BulkDestroyGalleries variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$BulkDestroyGalleries? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$BulkDestroyGalleries? onCompleted,
    graphql.OnMutationUpdate<Mutation$BulkDestroyGalleries>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$BulkDestroyGalleries(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationBulkDestroyGalleries,
         parserFn: _parserFn$Mutation$BulkDestroyGalleries,
       );

  final OnMutationCompleted$Mutation$BulkDestroyGalleries?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$BulkDestroyGalleries
    extends graphql.WatchQueryOptions<Mutation$BulkDestroyGalleries> {
  WatchOptions$Mutation$BulkDestroyGalleries({
    String? operationName,
    required Variables$Mutation$BulkDestroyGalleries variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$BulkDestroyGalleries? typedOptimisticResult,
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
         document: documentNodeMutationBulkDestroyGalleries,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$BulkDestroyGalleries,
       );
}

extension ClientExtension$Mutation$BulkDestroyGalleries
    on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$BulkDestroyGalleries>>
  mutate$BulkDestroyGalleries(
    Options$Mutation$BulkDestroyGalleries options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$BulkDestroyGalleries>
  watchMutation$BulkDestroyGalleries(
    WatchOptions$Mutation$BulkDestroyGalleries options,
  ) => this.watchMutation(options);
}

class Mutation$BulkDestroyGalleries$HookResult {
  Mutation$BulkDestroyGalleries$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$BulkDestroyGalleries runMutation;

  final graphql.QueryResult<Mutation$BulkDestroyGalleries> result;
}

Mutation$BulkDestroyGalleries$HookResult useMutation$BulkDestroyGalleries([
  WidgetOptions$Mutation$BulkDestroyGalleries? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$BulkDestroyGalleries(),
  );
  return Mutation$BulkDestroyGalleries$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$BulkDestroyGalleries>
useWatchMutation$BulkDestroyGalleries(
  WatchOptions$Mutation$BulkDestroyGalleries options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$BulkDestroyGalleries
    extends graphql.MutationOptions<Mutation$BulkDestroyGalleries> {
  WidgetOptions$Mutation$BulkDestroyGalleries({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$BulkDestroyGalleries? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$BulkDestroyGalleries? onCompleted,
    graphql.OnMutationUpdate<Mutation$BulkDestroyGalleries>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$BulkDestroyGalleries(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationBulkDestroyGalleries,
         parserFn: _parserFn$Mutation$BulkDestroyGalleries,
       );

  final OnMutationCompleted$Mutation$BulkDestroyGalleries?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$BulkDestroyGalleries =
    graphql.MultiSourceResult<Mutation$BulkDestroyGalleries> Function(
      Variables$Mutation$BulkDestroyGalleries, {
      Object? optimisticResult,
      Mutation$BulkDestroyGalleries? typedOptimisticResult,
    });
typedef Builder$Mutation$BulkDestroyGalleries = widgets.Widget Function(
  RunMutation$Mutation$BulkDestroyGalleries,
  graphql.QueryResult<Mutation$BulkDestroyGalleries>?,
);

class Mutation$BulkDestroyGalleries$Widget
    extends graphql_flutter.Mutation<Mutation$BulkDestroyGalleries> {
  Mutation$BulkDestroyGalleries$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$BulkDestroyGalleries? options,
    required Builder$Mutation$BulkDestroyGalleries builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$BulkDestroyGalleries(),
         builder: (run, result) => builder(
           (variables, {optimisticResult, typedOptimisticResult}) => run(
             variables.toJson(),
             optimisticResult:
                 optimisticResult ?? typedOptimisticResult?.toJson(),
           ),
           result,
         ),
       );
}

class Variables$Mutation$BulkDestroyPerformers {
  factory Variables$Mutation$BulkDestroyPerformers({
    required List<String> ids,
  }) => Variables$Mutation$BulkDestroyPerformers._({r'ids': ids});

  Variables$Mutation$BulkDestroyPerformers._(this._$data);

  factory Variables$Mutation$BulkDestroyPerformers.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$ids = data['ids'];
    result$data['ids'] = (l$ids as List<dynamic>)
        .map((e) => (e as String))
        .toList();
    return Variables$Mutation$BulkDestroyPerformers._(result$data);
  }

  Map<String, dynamic> _$data;

  List<String> get ids => (_$data['ids'] as List<String>);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$ids = ids;
    result$data['ids'] = l$ids.map((e) => e).toList();
    return result$data;
  }

  CopyWith$Variables$Mutation$BulkDestroyPerformers<
    Variables$Mutation$BulkDestroyPerformers
  >
  get copyWith =>
      CopyWith$Variables$Mutation$BulkDestroyPerformers(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$BulkDestroyPerformers ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$ids = ids;
    final lOther$ids = other.ids;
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
    return true;
  }

  @override
  int get hashCode {
    final l$ids = ids;
    return Object.hashAll([Object.hashAll(l$ids.map((v) => v))]);
  }
}

abstract class CopyWith$Variables$Mutation$BulkDestroyPerformers<TRes> {
  factory CopyWith$Variables$Mutation$BulkDestroyPerformers(
    Variables$Mutation$BulkDestroyPerformers instance,
    TRes Function(Variables$Mutation$BulkDestroyPerformers) then,
  ) = _CopyWithImpl$Variables$Mutation$BulkDestroyPerformers;

  factory CopyWith$Variables$Mutation$BulkDestroyPerformers.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$BulkDestroyPerformers;

  TRes call({List<String>? ids});
}

class _CopyWithImpl$Variables$Mutation$BulkDestroyPerformers<TRes>
    implements CopyWith$Variables$Mutation$BulkDestroyPerformers<TRes> {
  _CopyWithImpl$Variables$Mutation$BulkDestroyPerformers(
    this._instance,
    this._then,
  );

  final Variables$Mutation$BulkDestroyPerformers _instance;

  final TRes Function(Variables$Mutation$BulkDestroyPerformers) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? ids = _undefined}) => _then(
    Variables$Mutation$BulkDestroyPerformers._({
      ..._instance._$data,
      if (ids != _undefined && ids != null) 'ids': (ids as List<String>),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$BulkDestroyPerformers<TRes>
    implements CopyWith$Variables$Mutation$BulkDestroyPerformers<TRes> {
  _CopyWithStubImpl$Variables$Mutation$BulkDestroyPerformers(this._res);

  TRes _res;

  call({List<String>? ids}) => _res;
}

class Mutation$BulkDestroyPerformers {
  Mutation$BulkDestroyPerformers({
    required this.performersDestroy,
    this.$__typename = 'Mutation',
  });

  factory Mutation$BulkDestroyPerformers.fromJson(Map<String, dynamic> json) {
    final l$performersDestroy = json['performersDestroy'];
    final l$$__typename = json['__typename'];
    return Mutation$BulkDestroyPerformers(
      performersDestroy: (l$performersDestroy as bool),
      $__typename: (l$$__typename as String),
    );
  }

  final bool performersDestroy;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$performersDestroy = performersDestroy;
    _resultData['performersDestroy'] = l$performersDestroy;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$performersDestroy = performersDestroy;
    final l$$__typename = $__typename;
    return Object.hashAll([l$performersDestroy, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$BulkDestroyPerformers ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$performersDestroy = performersDestroy;
    final lOther$performersDestroy = other.performersDestroy;
    if (l$performersDestroy != lOther$performersDestroy) {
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

extension UtilityExtension$Mutation$BulkDestroyPerformers
    on Mutation$BulkDestroyPerformers {
  CopyWith$Mutation$BulkDestroyPerformers<Mutation$BulkDestroyPerformers>
  get copyWith => CopyWith$Mutation$BulkDestroyPerformers(this, (i) => i);
}

abstract class CopyWith$Mutation$BulkDestroyPerformers<TRes> {
  factory CopyWith$Mutation$BulkDestroyPerformers(
    Mutation$BulkDestroyPerformers instance,
    TRes Function(Mutation$BulkDestroyPerformers) then,
  ) = _CopyWithImpl$Mutation$BulkDestroyPerformers;

  factory CopyWith$Mutation$BulkDestroyPerformers.stub(TRes res) =
      _CopyWithStubImpl$Mutation$BulkDestroyPerformers;

  TRes call({bool? performersDestroy, String? $__typename});
}

class _CopyWithImpl$Mutation$BulkDestroyPerformers<TRes>
    implements CopyWith$Mutation$BulkDestroyPerformers<TRes> {
  _CopyWithImpl$Mutation$BulkDestroyPerformers(this._instance, this._then);

  final Mutation$BulkDestroyPerformers _instance;

  final TRes Function(Mutation$BulkDestroyPerformers) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? performersDestroy = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$BulkDestroyPerformers(
      performersDestroy:
          performersDestroy == _undefined || performersDestroy == null
          ? _instance.performersDestroy
          : (performersDestroy as bool),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Mutation$BulkDestroyPerformers<TRes>
    implements CopyWith$Mutation$BulkDestroyPerformers<TRes> {
  _CopyWithStubImpl$Mutation$BulkDestroyPerformers(this._res);

  TRes _res;

  call({bool? performersDestroy, String? $__typename}) => _res;
}

const documentNodeMutationBulkDestroyPerformers = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'BulkDestroyPerformers'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'ids')),
          type: ListTypeNode(
            type: NamedTypeNode(name: NameNode(value: 'ID'), isNonNull: true),
            isNonNull: true,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'performersDestroy'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'ids'),
                value: VariableNode(name: NameNode(value: 'ids')),
              ),
            ],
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
  ],
);
Mutation$BulkDestroyPerformers _parserFn$Mutation$BulkDestroyPerformers(
  Map<String, dynamic> data,
) => Mutation$BulkDestroyPerformers.fromJson(data);
typedef OnMutationCompleted$Mutation$BulkDestroyPerformers =
    FutureOr<void> Function(
      Map<String, dynamic>?,
      Mutation$BulkDestroyPerformers?,
    );

class Options$Mutation$BulkDestroyPerformers
    extends graphql.MutationOptions<Mutation$BulkDestroyPerformers> {
  Options$Mutation$BulkDestroyPerformers({
    String? operationName,
    required Variables$Mutation$BulkDestroyPerformers variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$BulkDestroyPerformers? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$BulkDestroyPerformers? onCompleted,
    graphql.OnMutationUpdate<Mutation$BulkDestroyPerformers>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$BulkDestroyPerformers(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationBulkDestroyPerformers,
         parserFn: _parserFn$Mutation$BulkDestroyPerformers,
       );

  final OnMutationCompleted$Mutation$BulkDestroyPerformers?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$BulkDestroyPerformers
    extends graphql.WatchQueryOptions<Mutation$BulkDestroyPerformers> {
  WatchOptions$Mutation$BulkDestroyPerformers({
    String? operationName,
    required Variables$Mutation$BulkDestroyPerformers variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$BulkDestroyPerformers? typedOptimisticResult,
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
         document: documentNodeMutationBulkDestroyPerformers,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$BulkDestroyPerformers,
       );
}

extension ClientExtension$Mutation$BulkDestroyPerformers
    on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$BulkDestroyPerformers>>
  mutate$BulkDestroyPerformers(
    Options$Mutation$BulkDestroyPerformers options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$BulkDestroyPerformers>
  watchMutation$BulkDestroyPerformers(
    WatchOptions$Mutation$BulkDestroyPerformers options,
  ) => this.watchMutation(options);
}

class Mutation$BulkDestroyPerformers$HookResult {
  Mutation$BulkDestroyPerformers$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$BulkDestroyPerformers runMutation;

  final graphql.QueryResult<Mutation$BulkDestroyPerformers> result;
}

Mutation$BulkDestroyPerformers$HookResult useMutation$BulkDestroyPerformers([
  WidgetOptions$Mutation$BulkDestroyPerformers? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$BulkDestroyPerformers(),
  );
  return Mutation$BulkDestroyPerformers$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$BulkDestroyPerformers>
useWatchMutation$BulkDestroyPerformers(
  WatchOptions$Mutation$BulkDestroyPerformers options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$BulkDestroyPerformers
    extends graphql.MutationOptions<Mutation$BulkDestroyPerformers> {
  WidgetOptions$Mutation$BulkDestroyPerformers({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$BulkDestroyPerformers? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$BulkDestroyPerformers? onCompleted,
    graphql.OnMutationUpdate<Mutation$BulkDestroyPerformers>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$BulkDestroyPerformers(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationBulkDestroyPerformers,
         parserFn: _parserFn$Mutation$BulkDestroyPerformers,
       );

  final OnMutationCompleted$Mutation$BulkDestroyPerformers?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$BulkDestroyPerformers =
    graphql.MultiSourceResult<Mutation$BulkDestroyPerformers> Function(
      Variables$Mutation$BulkDestroyPerformers, {
      Object? optimisticResult,
      Mutation$BulkDestroyPerformers? typedOptimisticResult,
    });
typedef Builder$Mutation$BulkDestroyPerformers = widgets.Widget Function(
  RunMutation$Mutation$BulkDestroyPerformers,
  graphql.QueryResult<Mutation$BulkDestroyPerformers>?,
);

class Mutation$BulkDestroyPerformers$Widget
    extends graphql_flutter.Mutation<Mutation$BulkDestroyPerformers> {
  Mutation$BulkDestroyPerformers$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$BulkDestroyPerformers? options,
    required Builder$Mutation$BulkDestroyPerformers builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$BulkDestroyPerformers(),
         builder: (run, result) => builder(
           (variables, {optimisticResult, typedOptimisticResult}) => run(
             variables.toJson(),
             optimisticResult:
                 optimisticResult ?? typedOptimisticResult?.toJson(),
           ),
           result,
         ),
       );
}

class Variables$Mutation$BulkDestroyStudios {
  factory Variables$Mutation$BulkDestroyStudios({required List<String> ids}) =>
      Variables$Mutation$BulkDestroyStudios._({r'ids': ids});

  Variables$Mutation$BulkDestroyStudios._(this._$data);

  factory Variables$Mutation$BulkDestroyStudios.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$ids = data['ids'];
    result$data['ids'] = (l$ids as List<dynamic>)
        .map((e) => (e as String))
        .toList();
    return Variables$Mutation$BulkDestroyStudios._(result$data);
  }

  Map<String, dynamic> _$data;

  List<String> get ids => (_$data['ids'] as List<String>);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$ids = ids;
    result$data['ids'] = l$ids.map((e) => e).toList();
    return result$data;
  }

  CopyWith$Variables$Mutation$BulkDestroyStudios<
    Variables$Mutation$BulkDestroyStudios
  >
  get copyWith =>
      CopyWith$Variables$Mutation$BulkDestroyStudios(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$BulkDestroyStudios ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$ids = ids;
    final lOther$ids = other.ids;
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
    return true;
  }

  @override
  int get hashCode {
    final l$ids = ids;
    return Object.hashAll([Object.hashAll(l$ids.map((v) => v))]);
  }
}

abstract class CopyWith$Variables$Mutation$BulkDestroyStudios<TRes> {
  factory CopyWith$Variables$Mutation$BulkDestroyStudios(
    Variables$Mutation$BulkDestroyStudios instance,
    TRes Function(Variables$Mutation$BulkDestroyStudios) then,
  ) = _CopyWithImpl$Variables$Mutation$BulkDestroyStudios;

  factory CopyWith$Variables$Mutation$BulkDestroyStudios.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$BulkDestroyStudios;

  TRes call({List<String>? ids});
}

class _CopyWithImpl$Variables$Mutation$BulkDestroyStudios<TRes>
    implements CopyWith$Variables$Mutation$BulkDestroyStudios<TRes> {
  _CopyWithImpl$Variables$Mutation$BulkDestroyStudios(
    this._instance,
    this._then,
  );

  final Variables$Mutation$BulkDestroyStudios _instance;

  final TRes Function(Variables$Mutation$BulkDestroyStudios) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? ids = _undefined}) => _then(
    Variables$Mutation$BulkDestroyStudios._({
      ..._instance._$data,
      if (ids != _undefined && ids != null) 'ids': (ids as List<String>),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$BulkDestroyStudios<TRes>
    implements CopyWith$Variables$Mutation$BulkDestroyStudios<TRes> {
  _CopyWithStubImpl$Variables$Mutation$BulkDestroyStudios(this._res);

  TRes _res;

  call({List<String>? ids}) => _res;
}

class Mutation$BulkDestroyStudios {
  Mutation$BulkDestroyStudios({
    required this.studiosDestroy,
    this.$__typename = 'Mutation',
  });

  factory Mutation$BulkDestroyStudios.fromJson(Map<String, dynamic> json) {
    final l$studiosDestroy = json['studiosDestroy'];
    final l$$__typename = json['__typename'];
    return Mutation$BulkDestroyStudios(
      studiosDestroy: (l$studiosDestroy as bool),
      $__typename: (l$$__typename as String),
    );
  }

  final bool studiosDestroy;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$studiosDestroy = studiosDestroy;
    _resultData['studiosDestroy'] = l$studiosDestroy;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$studiosDestroy = studiosDestroy;
    final l$$__typename = $__typename;
    return Object.hashAll([l$studiosDestroy, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$BulkDestroyStudios ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$studiosDestroy = studiosDestroy;
    final lOther$studiosDestroy = other.studiosDestroy;
    if (l$studiosDestroy != lOther$studiosDestroy) {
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

extension UtilityExtension$Mutation$BulkDestroyStudios
    on Mutation$BulkDestroyStudios {
  CopyWith$Mutation$BulkDestroyStudios<Mutation$BulkDestroyStudios>
  get copyWith => CopyWith$Mutation$BulkDestroyStudios(this, (i) => i);
}

abstract class CopyWith$Mutation$BulkDestroyStudios<TRes> {
  factory CopyWith$Mutation$BulkDestroyStudios(
    Mutation$BulkDestroyStudios instance,
    TRes Function(Mutation$BulkDestroyStudios) then,
  ) = _CopyWithImpl$Mutation$BulkDestroyStudios;

  factory CopyWith$Mutation$BulkDestroyStudios.stub(TRes res) =
      _CopyWithStubImpl$Mutation$BulkDestroyStudios;

  TRes call({bool? studiosDestroy, String? $__typename});
}

class _CopyWithImpl$Mutation$BulkDestroyStudios<TRes>
    implements CopyWith$Mutation$BulkDestroyStudios<TRes> {
  _CopyWithImpl$Mutation$BulkDestroyStudios(this._instance, this._then);

  final Mutation$BulkDestroyStudios _instance;

  final TRes Function(Mutation$BulkDestroyStudios) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? studiosDestroy = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$BulkDestroyStudios(
      studiosDestroy: studiosDestroy == _undefined || studiosDestroy == null
          ? _instance.studiosDestroy
          : (studiosDestroy as bool),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Mutation$BulkDestroyStudios<TRes>
    implements CopyWith$Mutation$BulkDestroyStudios<TRes> {
  _CopyWithStubImpl$Mutation$BulkDestroyStudios(this._res);

  TRes _res;

  call({bool? studiosDestroy, String? $__typename}) => _res;
}

const documentNodeMutationBulkDestroyStudios = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'BulkDestroyStudios'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'ids')),
          type: ListTypeNode(
            type: NamedTypeNode(name: NameNode(value: 'ID'), isNonNull: true),
            isNonNull: true,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'studiosDestroy'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'ids'),
                value: VariableNode(name: NameNode(value: 'ids')),
              ),
            ],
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
  ],
);
Mutation$BulkDestroyStudios _parserFn$Mutation$BulkDestroyStudios(
  Map<String, dynamic> data,
) => Mutation$BulkDestroyStudios.fromJson(data);
typedef OnMutationCompleted$Mutation$BulkDestroyStudios =
    FutureOr<void> Function(
      Map<String, dynamic>?,
      Mutation$BulkDestroyStudios?,
    );

class Options$Mutation$BulkDestroyStudios
    extends graphql.MutationOptions<Mutation$BulkDestroyStudios> {
  Options$Mutation$BulkDestroyStudios({
    String? operationName,
    required Variables$Mutation$BulkDestroyStudios variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$BulkDestroyStudios? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$BulkDestroyStudios? onCompleted,
    graphql.OnMutationUpdate<Mutation$BulkDestroyStudios>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$BulkDestroyStudios(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationBulkDestroyStudios,
         parserFn: _parserFn$Mutation$BulkDestroyStudios,
       );

  final OnMutationCompleted$Mutation$BulkDestroyStudios? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$BulkDestroyStudios
    extends graphql.WatchQueryOptions<Mutation$BulkDestroyStudios> {
  WatchOptions$Mutation$BulkDestroyStudios({
    String? operationName,
    required Variables$Mutation$BulkDestroyStudios variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$BulkDestroyStudios? typedOptimisticResult,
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
         document: documentNodeMutationBulkDestroyStudios,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$BulkDestroyStudios,
       );
}

extension ClientExtension$Mutation$BulkDestroyStudios on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$BulkDestroyStudios>>
  mutate$BulkDestroyStudios(
    Options$Mutation$BulkDestroyStudios options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$BulkDestroyStudios>
  watchMutation$BulkDestroyStudios(
    WatchOptions$Mutation$BulkDestroyStudios options,
  ) => this.watchMutation(options);
}

class Mutation$BulkDestroyStudios$HookResult {
  Mutation$BulkDestroyStudios$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$BulkDestroyStudios runMutation;

  final graphql.QueryResult<Mutation$BulkDestroyStudios> result;
}

Mutation$BulkDestroyStudios$HookResult useMutation$BulkDestroyStudios([
  WidgetOptions$Mutation$BulkDestroyStudios? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$BulkDestroyStudios(),
  );
  return Mutation$BulkDestroyStudios$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$BulkDestroyStudios>
useWatchMutation$BulkDestroyStudios(
  WatchOptions$Mutation$BulkDestroyStudios options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$BulkDestroyStudios
    extends graphql.MutationOptions<Mutation$BulkDestroyStudios> {
  WidgetOptions$Mutation$BulkDestroyStudios({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$BulkDestroyStudios? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$BulkDestroyStudios? onCompleted,
    graphql.OnMutationUpdate<Mutation$BulkDestroyStudios>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$BulkDestroyStudios(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationBulkDestroyStudios,
         parserFn: _parserFn$Mutation$BulkDestroyStudios,
       );

  final OnMutationCompleted$Mutation$BulkDestroyStudios? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$BulkDestroyStudios =
    graphql.MultiSourceResult<Mutation$BulkDestroyStudios> Function(
      Variables$Mutation$BulkDestroyStudios, {
      Object? optimisticResult,
      Mutation$BulkDestroyStudios? typedOptimisticResult,
    });
typedef Builder$Mutation$BulkDestroyStudios = widgets.Widget Function(
  RunMutation$Mutation$BulkDestroyStudios,
  graphql.QueryResult<Mutation$BulkDestroyStudios>?,
);

class Mutation$BulkDestroyStudios$Widget
    extends graphql_flutter.Mutation<Mutation$BulkDestroyStudios> {
  Mutation$BulkDestroyStudios$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$BulkDestroyStudios? options,
    required Builder$Mutation$BulkDestroyStudios builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$BulkDestroyStudios(),
         builder: (run, result) => builder(
           (variables, {optimisticResult, typedOptimisticResult}) => run(
             variables.toJson(),
             optimisticResult:
                 optimisticResult ?? typedOptimisticResult?.toJson(),
           ),
           result,
         ),
       );
}

class Variables$Mutation$BulkDestroyTags {
  factory Variables$Mutation$BulkDestroyTags({required List<String> ids}) =>
      Variables$Mutation$BulkDestroyTags._({r'ids': ids});

  Variables$Mutation$BulkDestroyTags._(this._$data);

  factory Variables$Mutation$BulkDestroyTags.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$ids = data['ids'];
    result$data['ids'] = (l$ids as List<dynamic>)
        .map((e) => (e as String))
        .toList();
    return Variables$Mutation$BulkDestroyTags._(result$data);
  }

  Map<String, dynamic> _$data;

  List<String> get ids => (_$data['ids'] as List<String>);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$ids = ids;
    result$data['ids'] = l$ids.map((e) => e).toList();
    return result$data;
  }

  CopyWith$Variables$Mutation$BulkDestroyTags<
    Variables$Mutation$BulkDestroyTags
  >
  get copyWith => CopyWith$Variables$Mutation$BulkDestroyTags(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$BulkDestroyTags ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$ids = ids;
    final lOther$ids = other.ids;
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
    return true;
  }

  @override
  int get hashCode {
    final l$ids = ids;
    return Object.hashAll([Object.hashAll(l$ids.map((v) => v))]);
  }
}

abstract class CopyWith$Variables$Mutation$BulkDestroyTags<TRes> {
  factory CopyWith$Variables$Mutation$BulkDestroyTags(
    Variables$Mutation$BulkDestroyTags instance,
    TRes Function(Variables$Mutation$BulkDestroyTags) then,
  ) = _CopyWithImpl$Variables$Mutation$BulkDestroyTags;

  factory CopyWith$Variables$Mutation$BulkDestroyTags.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$BulkDestroyTags;

  TRes call({List<String>? ids});
}

class _CopyWithImpl$Variables$Mutation$BulkDestroyTags<TRes>
    implements CopyWith$Variables$Mutation$BulkDestroyTags<TRes> {
  _CopyWithImpl$Variables$Mutation$BulkDestroyTags(this._instance, this._then);

  final Variables$Mutation$BulkDestroyTags _instance;

  final TRes Function(Variables$Mutation$BulkDestroyTags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? ids = _undefined}) => _then(
    Variables$Mutation$BulkDestroyTags._({
      ..._instance._$data,
      if (ids != _undefined && ids != null) 'ids': (ids as List<String>),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$BulkDestroyTags<TRes>
    implements CopyWith$Variables$Mutation$BulkDestroyTags<TRes> {
  _CopyWithStubImpl$Variables$Mutation$BulkDestroyTags(this._res);

  TRes _res;

  call({List<String>? ids}) => _res;
}

class Mutation$BulkDestroyTags {
  Mutation$BulkDestroyTags({
    required this.tagsDestroy,
    this.$__typename = 'Mutation',
  });

  factory Mutation$BulkDestroyTags.fromJson(Map<String, dynamic> json) {
    final l$tagsDestroy = json['tagsDestroy'];
    final l$$__typename = json['__typename'];
    return Mutation$BulkDestroyTags(
      tagsDestroy: (l$tagsDestroy as bool),
      $__typename: (l$$__typename as String),
    );
  }

  final bool tagsDestroy;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$tagsDestroy = tagsDestroy;
    _resultData['tagsDestroy'] = l$tagsDestroy;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$tagsDestroy = tagsDestroy;
    final l$$__typename = $__typename;
    return Object.hashAll([l$tagsDestroy, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$BulkDestroyTags ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$tagsDestroy = tagsDestroy;
    final lOther$tagsDestroy = other.tagsDestroy;
    if (l$tagsDestroy != lOther$tagsDestroy) {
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

extension UtilityExtension$Mutation$BulkDestroyTags
    on Mutation$BulkDestroyTags {
  CopyWith$Mutation$BulkDestroyTags<Mutation$BulkDestroyTags> get copyWith =>
      CopyWith$Mutation$BulkDestroyTags(this, (i) => i);
}

abstract class CopyWith$Mutation$BulkDestroyTags<TRes> {
  factory CopyWith$Mutation$BulkDestroyTags(
    Mutation$BulkDestroyTags instance,
    TRes Function(Mutation$BulkDestroyTags) then,
  ) = _CopyWithImpl$Mutation$BulkDestroyTags;

  factory CopyWith$Mutation$BulkDestroyTags.stub(TRes res) =
      _CopyWithStubImpl$Mutation$BulkDestroyTags;

  TRes call({bool? tagsDestroy, String? $__typename});
}

class _CopyWithImpl$Mutation$BulkDestroyTags<TRes>
    implements CopyWith$Mutation$BulkDestroyTags<TRes> {
  _CopyWithImpl$Mutation$BulkDestroyTags(this._instance, this._then);

  final Mutation$BulkDestroyTags _instance;

  final TRes Function(Mutation$BulkDestroyTags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? tagsDestroy = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$BulkDestroyTags(
      tagsDestroy: tagsDestroy == _undefined || tagsDestroy == null
          ? _instance.tagsDestroy
          : (tagsDestroy as bool),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Mutation$BulkDestroyTags<TRes>
    implements CopyWith$Mutation$BulkDestroyTags<TRes> {
  _CopyWithStubImpl$Mutation$BulkDestroyTags(this._res);

  TRes _res;

  call({bool? tagsDestroy, String? $__typename}) => _res;
}

const documentNodeMutationBulkDestroyTags = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'BulkDestroyTags'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'ids')),
          type: ListTypeNode(
            type: NamedTypeNode(name: NameNode(value: 'ID'), isNonNull: true),
            isNonNull: true,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'tagsDestroy'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'ids'),
                value: VariableNode(name: NameNode(value: 'ids')),
              ),
            ],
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
  ],
);
Mutation$BulkDestroyTags _parserFn$Mutation$BulkDestroyTags(
  Map<String, dynamic> data,
) => Mutation$BulkDestroyTags.fromJson(data);
typedef OnMutationCompleted$Mutation$BulkDestroyTags = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$BulkDestroyTags?,
);

class Options$Mutation$BulkDestroyTags
    extends graphql.MutationOptions<Mutation$BulkDestroyTags> {
  Options$Mutation$BulkDestroyTags({
    String? operationName,
    required Variables$Mutation$BulkDestroyTags variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$BulkDestroyTags? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$BulkDestroyTags? onCompleted,
    graphql.OnMutationUpdate<Mutation$BulkDestroyTags>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null ? null : _parserFn$Mutation$BulkDestroyTags(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationBulkDestroyTags,
         parserFn: _parserFn$Mutation$BulkDestroyTags,
       );

  final OnMutationCompleted$Mutation$BulkDestroyTags? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$BulkDestroyTags
    extends graphql.WatchQueryOptions<Mutation$BulkDestroyTags> {
  WatchOptions$Mutation$BulkDestroyTags({
    String? operationName,
    required Variables$Mutation$BulkDestroyTags variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$BulkDestroyTags? typedOptimisticResult,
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
         document: documentNodeMutationBulkDestroyTags,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$BulkDestroyTags,
       );
}

extension ClientExtension$Mutation$BulkDestroyTags on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$BulkDestroyTags>> mutate$BulkDestroyTags(
    Options$Mutation$BulkDestroyTags options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$BulkDestroyTags>
  watchMutation$BulkDestroyTags(
    WatchOptions$Mutation$BulkDestroyTags options,
  ) => this.watchMutation(options);
}

class Mutation$BulkDestroyTags$HookResult {
  Mutation$BulkDestroyTags$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$BulkDestroyTags runMutation;

  final graphql.QueryResult<Mutation$BulkDestroyTags> result;
}

Mutation$BulkDestroyTags$HookResult useMutation$BulkDestroyTags([
  WidgetOptions$Mutation$BulkDestroyTags? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$BulkDestroyTags(),
  );
  return Mutation$BulkDestroyTags$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$BulkDestroyTags>
useWatchMutation$BulkDestroyTags(
  WatchOptions$Mutation$BulkDestroyTags options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$BulkDestroyTags
    extends graphql.MutationOptions<Mutation$BulkDestroyTags> {
  WidgetOptions$Mutation$BulkDestroyTags({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$BulkDestroyTags? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$BulkDestroyTags? onCompleted,
    graphql.OnMutationUpdate<Mutation$BulkDestroyTags>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null ? null : _parserFn$Mutation$BulkDestroyTags(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationBulkDestroyTags,
         parserFn: _parserFn$Mutation$BulkDestroyTags,
       );

  final OnMutationCompleted$Mutation$BulkDestroyTags? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$BulkDestroyTags =
    graphql.MultiSourceResult<Mutation$BulkDestroyTags> Function(
      Variables$Mutation$BulkDestroyTags, {
      Object? optimisticResult,
      Mutation$BulkDestroyTags? typedOptimisticResult,
    });
typedef Builder$Mutation$BulkDestroyTags = widgets.Widget Function(
  RunMutation$Mutation$BulkDestroyTags,
  graphql.QueryResult<Mutation$BulkDestroyTags>?,
);

class Mutation$BulkDestroyTags$Widget
    extends graphql_flutter.Mutation<Mutation$BulkDestroyTags> {
  Mutation$BulkDestroyTags$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$BulkDestroyTags? options,
    required Builder$Mutation$BulkDestroyTags builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$BulkDestroyTags(),
         builder: (run, result) => builder(
           (variables, {optimisticResult, typedOptimisticResult}) => run(
             variables.toJson(),
             optimisticResult:
                 optimisticResult ?? typedOptimisticResult?.toJson(),
           ),
           result,
         ),
       );
}

class Variables$Mutation$BulkDestroyGroups {
  factory Variables$Mutation$BulkDestroyGroups({required List<String> ids}) =>
      Variables$Mutation$BulkDestroyGroups._({r'ids': ids});

  Variables$Mutation$BulkDestroyGroups._(this._$data);

  factory Variables$Mutation$BulkDestroyGroups.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$ids = data['ids'];
    result$data['ids'] = (l$ids as List<dynamic>)
        .map((e) => (e as String))
        .toList();
    return Variables$Mutation$BulkDestroyGroups._(result$data);
  }

  Map<String, dynamic> _$data;

  List<String> get ids => (_$data['ids'] as List<String>);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$ids = ids;
    result$data['ids'] = l$ids.map((e) => e).toList();
    return result$data;
  }

  CopyWith$Variables$Mutation$BulkDestroyGroups<
    Variables$Mutation$BulkDestroyGroups
  >
  get copyWith => CopyWith$Variables$Mutation$BulkDestroyGroups(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$BulkDestroyGroups ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$ids = ids;
    final lOther$ids = other.ids;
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
    return true;
  }

  @override
  int get hashCode {
    final l$ids = ids;
    return Object.hashAll([Object.hashAll(l$ids.map((v) => v))]);
  }
}

abstract class CopyWith$Variables$Mutation$BulkDestroyGroups<TRes> {
  factory CopyWith$Variables$Mutation$BulkDestroyGroups(
    Variables$Mutation$BulkDestroyGroups instance,
    TRes Function(Variables$Mutation$BulkDestroyGroups) then,
  ) = _CopyWithImpl$Variables$Mutation$BulkDestroyGroups;

  factory CopyWith$Variables$Mutation$BulkDestroyGroups.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$BulkDestroyGroups;

  TRes call({List<String>? ids});
}

class _CopyWithImpl$Variables$Mutation$BulkDestroyGroups<TRes>
    implements CopyWith$Variables$Mutation$BulkDestroyGroups<TRes> {
  _CopyWithImpl$Variables$Mutation$BulkDestroyGroups(
    this._instance,
    this._then,
  );

  final Variables$Mutation$BulkDestroyGroups _instance;

  final TRes Function(Variables$Mutation$BulkDestroyGroups) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? ids = _undefined}) => _then(
    Variables$Mutation$BulkDestroyGroups._({
      ..._instance._$data,
      if (ids != _undefined && ids != null) 'ids': (ids as List<String>),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$BulkDestroyGroups<TRes>
    implements CopyWith$Variables$Mutation$BulkDestroyGroups<TRes> {
  _CopyWithStubImpl$Variables$Mutation$BulkDestroyGroups(this._res);

  TRes _res;

  call({List<String>? ids}) => _res;
}

class Mutation$BulkDestroyGroups {
  Mutation$BulkDestroyGroups({
    required this.groupsDestroy,
    this.$__typename = 'Mutation',
  });

  factory Mutation$BulkDestroyGroups.fromJson(Map<String, dynamic> json) {
    final l$groupsDestroy = json['groupsDestroy'];
    final l$$__typename = json['__typename'];
    return Mutation$BulkDestroyGroups(
      groupsDestroy: (l$groupsDestroy as bool),
      $__typename: (l$$__typename as String),
    );
  }

  final bool groupsDestroy;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$groupsDestroy = groupsDestroy;
    _resultData['groupsDestroy'] = l$groupsDestroy;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$groupsDestroy = groupsDestroy;
    final l$$__typename = $__typename;
    return Object.hashAll([l$groupsDestroy, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$BulkDestroyGroups ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$groupsDestroy = groupsDestroy;
    final lOther$groupsDestroy = other.groupsDestroy;
    if (l$groupsDestroy != lOther$groupsDestroy) {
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

extension UtilityExtension$Mutation$BulkDestroyGroups
    on Mutation$BulkDestroyGroups {
  CopyWith$Mutation$BulkDestroyGroups<Mutation$BulkDestroyGroups>
  get copyWith => CopyWith$Mutation$BulkDestroyGroups(this, (i) => i);
}

abstract class CopyWith$Mutation$BulkDestroyGroups<TRes> {
  factory CopyWith$Mutation$BulkDestroyGroups(
    Mutation$BulkDestroyGroups instance,
    TRes Function(Mutation$BulkDestroyGroups) then,
  ) = _CopyWithImpl$Mutation$BulkDestroyGroups;

  factory CopyWith$Mutation$BulkDestroyGroups.stub(TRes res) =
      _CopyWithStubImpl$Mutation$BulkDestroyGroups;

  TRes call({bool? groupsDestroy, String? $__typename});
}

class _CopyWithImpl$Mutation$BulkDestroyGroups<TRes>
    implements CopyWith$Mutation$BulkDestroyGroups<TRes> {
  _CopyWithImpl$Mutation$BulkDestroyGroups(this._instance, this._then);

  final Mutation$BulkDestroyGroups _instance;

  final TRes Function(Mutation$BulkDestroyGroups) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? groupsDestroy = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$BulkDestroyGroups(
      groupsDestroy: groupsDestroy == _undefined || groupsDestroy == null
          ? _instance.groupsDestroy
          : (groupsDestroy as bool),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Mutation$BulkDestroyGroups<TRes>
    implements CopyWith$Mutation$BulkDestroyGroups<TRes> {
  _CopyWithStubImpl$Mutation$BulkDestroyGroups(this._res);

  TRes _res;

  call({bool? groupsDestroy, String? $__typename}) => _res;
}

const documentNodeMutationBulkDestroyGroups = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'BulkDestroyGroups'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'ids')),
          type: ListTypeNode(
            type: NamedTypeNode(name: NameNode(value: 'ID'), isNonNull: true),
            isNonNull: true,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'groupsDestroy'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'ids'),
                value: VariableNode(name: NameNode(value: 'ids')),
              ),
            ],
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
  ],
);
Mutation$BulkDestroyGroups _parserFn$Mutation$BulkDestroyGroups(
  Map<String, dynamic> data,
) => Mutation$BulkDestroyGroups.fromJson(data);
typedef OnMutationCompleted$Mutation$BulkDestroyGroups =
    FutureOr<void> Function(Map<String, dynamic>?, Mutation$BulkDestroyGroups?);

class Options$Mutation$BulkDestroyGroups
    extends graphql.MutationOptions<Mutation$BulkDestroyGroups> {
  Options$Mutation$BulkDestroyGroups({
    String? operationName,
    required Variables$Mutation$BulkDestroyGroups variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$BulkDestroyGroups? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$BulkDestroyGroups? onCompleted,
    graphql.OnMutationUpdate<Mutation$BulkDestroyGroups>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$BulkDestroyGroups(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationBulkDestroyGroups,
         parserFn: _parserFn$Mutation$BulkDestroyGroups,
       );

  final OnMutationCompleted$Mutation$BulkDestroyGroups? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$BulkDestroyGroups
    extends graphql.WatchQueryOptions<Mutation$BulkDestroyGroups> {
  WatchOptions$Mutation$BulkDestroyGroups({
    String? operationName,
    required Variables$Mutation$BulkDestroyGroups variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$BulkDestroyGroups? typedOptimisticResult,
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
         document: documentNodeMutationBulkDestroyGroups,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$BulkDestroyGroups,
       );
}

extension ClientExtension$Mutation$BulkDestroyGroups on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$BulkDestroyGroups>>
  mutate$BulkDestroyGroups(Options$Mutation$BulkDestroyGroups options) async =>
      await this.mutate(options);

  graphql.ObservableQuery<Mutation$BulkDestroyGroups>
  watchMutation$BulkDestroyGroups(
    WatchOptions$Mutation$BulkDestroyGroups options,
  ) => this.watchMutation(options);
}

class Mutation$BulkDestroyGroups$HookResult {
  Mutation$BulkDestroyGroups$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$BulkDestroyGroups runMutation;

  final graphql.QueryResult<Mutation$BulkDestroyGroups> result;
}

Mutation$BulkDestroyGroups$HookResult useMutation$BulkDestroyGroups([
  WidgetOptions$Mutation$BulkDestroyGroups? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$BulkDestroyGroups(),
  );
  return Mutation$BulkDestroyGroups$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$BulkDestroyGroups>
useWatchMutation$BulkDestroyGroups(
  WatchOptions$Mutation$BulkDestroyGroups options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$BulkDestroyGroups
    extends graphql.MutationOptions<Mutation$BulkDestroyGroups> {
  WidgetOptions$Mutation$BulkDestroyGroups({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$BulkDestroyGroups? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$BulkDestroyGroups? onCompleted,
    graphql.OnMutationUpdate<Mutation$BulkDestroyGroups>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$BulkDestroyGroups(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationBulkDestroyGroups,
         parserFn: _parserFn$Mutation$BulkDestroyGroups,
       );

  final OnMutationCompleted$Mutation$BulkDestroyGroups? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$BulkDestroyGroups =
    graphql.MultiSourceResult<Mutation$BulkDestroyGroups> Function(
      Variables$Mutation$BulkDestroyGroups, {
      Object? optimisticResult,
      Mutation$BulkDestroyGroups? typedOptimisticResult,
    });
typedef Builder$Mutation$BulkDestroyGroups = widgets.Widget Function(
  RunMutation$Mutation$BulkDestroyGroups,
  graphql.QueryResult<Mutation$BulkDestroyGroups>?,
);

class Mutation$BulkDestroyGroups$Widget
    extends graphql_flutter.Mutation<Mutation$BulkDestroyGroups> {
  Mutation$BulkDestroyGroups$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$BulkDestroyGroups? options,
    required Builder$Mutation$BulkDestroyGroups builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$BulkDestroyGroups(),
         builder: (run, result) => builder(
           (variables, {optimisticResult, typedOptimisticResult}) => run(
             variables.toJson(),
             optimisticResult:
                 optimisticResult ?? typedOptimisticResult?.toJson(),
           ),
           result,
         ),
       );
}

class Variables$Mutation$BulkDestroyMarkers {
  factory Variables$Mutation$BulkDestroyMarkers({required List<String> ids}) =>
      Variables$Mutation$BulkDestroyMarkers._({r'ids': ids});

  Variables$Mutation$BulkDestroyMarkers._(this._$data);

  factory Variables$Mutation$BulkDestroyMarkers.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$ids = data['ids'];
    result$data['ids'] = (l$ids as List<dynamic>)
        .map((e) => (e as String))
        .toList();
    return Variables$Mutation$BulkDestroyMarkers._(result$data);
  }

  Map<String, dynamic> _$data;

  List<String> get ids => (_$data['ids'] as List<String>);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$ids = ids;
    result$data['ids'] = l$ids.map((e) => e).toList();
    return result$data;
  }

  CopyWith$Variables$Mutation$BulkDestroyMarkers<
    Variables$Mutation$BulkDestroyMarkers
  >
  get copyWith =>
      CopyWith$Variables$Mutation$BulkDestroyMarkers(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$BulkDestroyMarkers ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$ids = ids;
    final lOther$ids = other.ids;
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
    return true;
  }

  @override
  int get hashCode {
    final l$ids = ids;
    return Object.hashAll([Object.hashAll(l$ids.map((v) => v))]);
  }
}

abstract class CopyWith$Variables$Mutation$BulkDestroyMarkers<TRes> {
  factory CopyWith$Variables$Mutation$BulkDestroyMarkers(
    Variables$Mutation$BulkDestroyMarkers instance,
    TRes Function(Variables$Mutation$BulkDestroyMarkers) then,
  ) = _CopyWithImpl$Variables$Mutation$BulkDestroyMarkers;

  factory CopyWith$Variables$Mutation$BulkDestroyMarkers.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$BulkDestroyMarkers;

  TRes call({List<String>? ids});
}

class _CopyWithImpl$Variables$Mutation$BulkDestroyMarkers<TRes>
    implements CopyWith$Variables$Mutation$BulkDestroyMarkers<TRes> {
  _CopyWithImpl$Variables$Mutation$BulkDestroyMarkers(
    this._instance,
    this._then,
  );

  final Variables$Mutation$BulkDestroyMarkers _instance;

  final TRes Function(Variables$Mutation$BulkDestroyMarkers) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? ids = _undefined}) => _then(
    Variables$Mutation$BulkDestroyMarkers._({
      ..._instance._$data,
      if (ids != _undefined && ids != null) 'ids': (ids as List<String>),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$BulkDestroyMarkers<TRes>
    implements CopyWith$Variables$Mutation$BulkDestroyMarkers<TRes> {
  _CopyWithStubImpl$Variables$Mutation$BulkDestroyMarkers(this._res);

  TRes _res;

  call({List<String>? ids}) => _res;
}

class Mutation$BulkDestroyMarkers {
  Mutation$BulkDestroyMarkers({
    required this.sceneMarkersDestroy,
    this.$__typename = 'Mutation',
  });

  factory Mutation$BulkDestroyMarkers.fromJson(Map<String, dynamic> json) {
    final l$sceneMarkersDestroy = json['sceneMarkersDestroy'];
    final l$$__typename = json['__typename'];
    return Mutation$BulkDestroyMarkers(
      sceneMarkersDestroy: (l$sceneMarkersDestroy as bool),
      $__typename: (l$$__typename as String),
    );
  }

  final bool sceneMarkersDestroy;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$sceneMarkersDestroy = sceneMarkersDestroy;
    _resultData['sceneMarkersDestroy'] = l$sceneMarkersDestroy;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$sceneMarkersDestroy = sceneMarkersDestroy;
    final l$$__typename = $__typename;
    return Object.hashAll([l$sceneMarkersDestroy, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$BulkDestroyMarkers ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$sceneMarkersDestroy = sceneMarkersDestroy;
    final lOther$sceneMarkersDestroy = other.sceneMarkersDestroy;
    if (l$sceneMarkersDestroy != lOther$sceneMarkersDestroy) {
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

extension UtilityExtension$Mutation$BulkDestroyMarkers
    on Mutation$BulkDestroyMarkers {
  CopyWith$Mutation$BulkDestroyMarkers<Mutation$BulkDestroyMarkers>
  get copyWith => CopyWith$Mutation$BulkDestroyMarkers(this, (i) => i);
}

abstract class CopyWith$Mutation$BulkDestroyMarkers<TRes> {
  factory CopyWith$Mutation$BulkDestroyMarkers(
    Mutation$BulkDestroyMarkers instance,
    TRes Function(Mutation$BulkDestroyMarkers) then,
  ) = _CopyWithImpl$Mutation$BulkDestroyMarkers;

  factory CopyWith$Mutation$BulkDestroyMarkers.stub(TRes res) =
      _CopyWithStubImpl$Mutation$BulkDestroyMarkers;

  TRes call({bool? sceneMarkersDestroy, String? $__typename});
}

class _CopyWithImpl$Mutation$BulkDestroyMarkers<TRes>
    implements CopyWith$Mutation$BulkDestroyMarkers<TRes> {
  _CopyWithImpl$Mutation$BulkDestroyMarkers(this._instance, this._then);

  final Mutation$BulkDestroyMarkers _instance;

  final TRes Function(Mutation$BulkDestroyMarkers) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? sceneMarkersDestroy = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$BulkDestroyMarkers(
      sceneMarkersDestroy:
          sceneMarkersDestroy == _undefined || sceneMarkersDestroy == null
          ? _instance.sceneMarkersDestroy
          : (sceneMarkersDestroy as bool),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Mutation$BulkDestroyMarkers<TRes>
    implements CopyWith$Mutation$BulkDestroyMarkers<TRes> {
  _CopyWithStubImpl$Mutation$BulkDestroyMarkers(this._res);

  TRes _res;

  call({bool? sceneMarkersDestroy, String? $__typename}) => _res;
}

const documentNodeMutationBulkDestroyMarkers = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'BulkDestroyMarkers'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'ids')),
          type: ListTypeNode(
            type: NamedTypeNode(name: NameNode(value: 'ID'), isNonNull: true),
            isNonNull: true,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'sceneMarkersDestroy'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'ids'),
                value: VariableNode(name: NameNode(value: 'ids')),
              ),
            ],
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
  ],
);
Mutation$BulkDestroyMarkers _parserFn$Mutation$BulkDestroyMarkers(
  Map<String, dynamic> data,
) => Mutation$BulkDestroyMarkers.fromJson(data);
typedef OnMutationCompleted$Mutation$BulkDestroyMarkers =
    FutureOr<void> Function(
      Map<String, dynamic>?,
      Mutation$BulkDestroyMarkers?,
    );

class Options$Mutation$BulkDestroyMarkers
    extends graphql.MutationOptions<Mutation$BulkDestroyMarkers> {
  Options$Mutation$BulkDestroyMarkers({
    String? operationName,
    required Variables$Mutation$BulkDestroyMarkers variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$BulkDestroyMarkers? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$BulkDestroyMarkers? onCompleted,
    graphql.OnMutationUpdate<Mutation$BulkDestroyMarkers>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$BulkDestroyMarkers(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationBulkDestroyMarkers,
         parserFn: _parserFn$Mutation$BulkDestroyMarkers,
       );

  final OnMutationCompleted$Mutation$BulkDestroyMarkers? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$BulkDestroyMarkers
    extends graphql.WatchQueryOptions<Mutation$BulkDestroyMarkers> {
  WatchOptions$Mutation$BulkDestroyMarkers({
    String? operationName,
    required Variables$Mutation$BulkDestroyMarkers variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$BulkDestroyMarkers? typedOptimisticResult,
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
         document: documentNodeMutationBulkDestroyMarkers,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$BulkDestroyMarkers,
       );
}

extension ClientExtension$Mutation$BulkDestroyMarkers on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$BulkDestroyMarkers>>
  mutate$BulkDestroyMarkers(
    Options$Mutation$BulkDestroyMarkers options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$BulkDestroyMarkers>
  watchMutation$BulkDestroyMarkers(
    WatchOptions$Mutation$BulkDestroyMarkers options,
  ) => this.watchMutation(options);
}

class Mutation$BulkDestroyMarkers$HookResult {
  Mutation$BulkDestroyMarkers$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$BulkDestroyMarkers runMutation;

  final graphql.QueryResult<Mutation$BulkDestroyMarkers> result;
}

Mutation$BulkDestroyMarkers$HookResult useMutation$BulkDestroyMarkers([
  WidgetOptions$Mutation$BulkDestroyMarkers? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$BulkDestroyMarkers(),
  );
  return Mutation$BulkDestroyMarkers$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$BulkDestroyMarkers>
useWatchMutation$BulkDestroyMarkers(
  WatchOptions$Mutation$BulkDestroyMarkers options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$BulkDestroyMarkers
    extends graphql.MutationOptions<Mutation$BulkDestroyMarkers> {
  WidgetOptions$Mutation$BulkDestroyMarkers({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$BulkDestroyMarkers? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$BulkDestroyMarkers? onCompleted,
    graphql.OnMutationUpdate<Mutation$BulkDestroyMarkers>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$BulkDestroyMarkers(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationBulkDestroyMarkers,
         parserFn: _parserFn$Mutation$BulkDestroyMarkers,
       );

  final OnMutationCompleted$Mutation$BulkDestroyMarkers? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$BulkDestroyMarkers =
    graphql.MultiSourceResult<Mutation$BulkDestroyMarkers> Function(
      Variables$Mutation$BulkDestroyMarkers, {
      Object? optimisticResult,
      Mutation$BulkDestroyMarkers? typedOptimisticResult,
    });
typedef Builder$Mutation$BulkDestroyMarkers = widgets.Widget Function(
  RunMutation$Mutation$BulkDestroyMarkers,
  graphql.QueryResult<Mutation$BulkDestroyMarkers>?,
);

class Mutation$BulkDestroyMarkers$Widget
    extends graphql_flutter.Mutation<Mutation$BulkDestroyMarkers> {
  Mutation$BulkDestroyMarkers$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$BulkDestroyMarkers? options,
    required Builder$Mutation$BulkDestroyMarkers builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$BulkDestroyMarkers(),
         builder: (run, result) => builder(
           (variables, {optimisticResult, typedOptimisticResult}) => run(
             variables.toJson(),
             optimisticResult:
                 optimisticResult ?? typedOptimisticResult?.toJson(),
           ),
           result,
         ),
       );
}

class Variables$Mutation$GalleryAddImages {
  factory Variables$Mutation$GalleryAddImages({
    required Input$GalleryAddInput input,
  }) => Variables$Mutation$GalleryAddImages._({r'input': input});

  Variables$Mutation$GalleryAddImages._(this._$data);

  factory Variables$Mutation$GalleryAddImages.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$GalleryAddInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$GalleryAddImages._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$GalleryAddInput get input => (_$data['input'] as Input$GalleryAddInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$GalleryAddImages<
    Variables$Mutation$GalleryAddImages
  >
  get copyWith => CopyWith$Variables$Mutation$GalleryAddImages(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$GalleryAddImages ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$input = input;
    final lOther$input = other.input;
    if (l$input != lOther$input) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$input = input;
    return Object.hashAll([l$input]);
  }
}

abstract class CopyWith$Variables$Mutation$GalleryAddImages<TRes> {
  factory CopyWith$Variables$Mutation$GalleryAddImages(
    Variables$Mutation$GalleryAddImages instance,
    TRes Function(Variables$Mutation$GalleryAddImages) then,
  ) = _CopyWithImpl$Variables$Mutation$GalleryAddImages;

  factory CopyWith$Variables$Mutation$GalleryAddImages.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$GalleryAddImages;

  TRes call({Input$GalleryAddInput? input});
}

class _CopyWithImpl$Variables$Mutation$GalleryAddImages<TRes>
    implements CopyWith$Variables$Mutation$GalleryAddImages<TRes> {
  _CopyWithImpl$Variables$Mutation$GalleryAddImages(this._instance, this._then);

  final Variables$Mutation$GalleryAddImages _instance;

  final TRes Function(Variables$Mutation$GalleryAddImages) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$GalleryAddImages._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$GalleryAddInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$GalleryAddImages<TRes>
    implements CopyWith$Variables$Mutation$GalleryAddImages<TRes> {
  _CopyWithStubImpl$Variables$Mutation$GalleryAddImages(this._res);

  TRes _res;

  call({Input$GalleryAddInput? input}) => _res;
}

class Mutation$GalleryAddImages {
  Mutation$GalleryAddImages({
    required this.addGalleryImages,
    this.$__typename = 'Mutation',
  });

  factory Mutation$GalleryAddImages.fromJson(Map<String, dynamic> json) {
    final l$addGalleryImages = json['addGalleryImages'];
    final l$$__typename = json['__typename'];
    return Mutation$GalleryAddImages(
      addGalleryImages: (l$addGalleryImages as bool),
      $__typename: (l$$__typename as String),
    );
  }

  final bool addGalleryImages;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$addGalleryImages = addGalleryImages;
    _resultData['addGalleryImages'] = l$addGalleryImages;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$addGalleryImages = addGalleryImages;
    final l$$__typename = $__typename;
    return Object.hashAll([l$addGalleryImages, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$GalleryAddImages ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$addGalleryImages = addGalleryImages;
    final lOther$addGalleryImages = other.addGalleryImages;
    if (l$addGalleryImages != lOther$addGalleryImages) {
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

extension UtilityExtension$Mutation$GalleryAddImages
    on Mutation$GalleryAddImages {
  CopyWith$Mutation$GalleryAddImages<Mutation$GalleryAddImages> get copyWith =>
      CopyWith$Mutation$GalleryAddImages(this, (i) => i);
}

abstract class CopyWith$Mutation$GalleryAddImages<TRes> {
  factory CopyWith$Mutation$GalleryAddImages(
    Mutation$GalleryAddImages instance,
    TRes Function(Mutation$GalleryAddImages) then,
  ) = _CopyWithImpl$Mutation$GalleryAddImages;

  factory CopyWith$Mutation$GalleryAddImages.stub(TRes res) =
      _CopyWithStubImpl$Mutation$GalleryAddImages;

  TRes call({bool? addGalleryImages, String? $__typename});
}

class _CopyWithImpl$Mutation$GalleryAddImages<TRes>
    implements CopyWith$Mutation$GalleryAddImages<TRes> {
  _CopyWithImpl$Mutation$GalleryAddImages(this._instance, this._then);

  final Mutation$GalleryAddImages _instance;

  final TRes Function(Mutation$GalleryAddImages) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? addGalleryImages = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$GalleryAddImages(
      addGalleryImages:
          addGalleryImages == _undefined || addGalleryImages == null
          ? _instance.addGalleryImages
          : (addGalleryImages as bool),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Mutation$GalleryAddImages<TRes>
    implements CopyWith$Mutation$GalleryAddImages<TRes> {
  _CopyWithStubImpl$Mutation$GalleryAddImages(this._res);

  TRes _res;

  call({bool? addGalleryImages, String? $__typename}) => _res;
}

const documentNodeMutationGalleryAddImages = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'GalleryAddImages'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'GalleryAddInput'),
            isNonNull: true,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'addGalleryImages'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'input'),
                value: VariableNode(name: NameNode(value: 'input')),
              ),
            ],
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
  ],
);
Mutation$GalleryAddImages _parserFn$Mutation$GalleryAddImages(
  Map<String, dynamic> data,
) => Mutation$GalleryAddImages.fromJson(data);
typedef OnMutationCompleted$Mutation$GalleryAddImages = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$GalleryAddImages?,
);

class Options$Mutation$GalleryAddImages
    extends graphql.MutationOptions<Mutation$GalleryAddImages> {
  Options$Mutation$GalleryAddImages({
    String? operationName,
    required Variables$Mutation$GalleryAddImages variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$GalleryAddImages? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$GalleryAddImages? onCompleted,
    graphql.OnMutationUpdate<Mutation$GalleryAddImages>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$GalleryAddImages(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationGalleryAddImages,
         parserFn: _parserFn$Mutation$GalleryAddImages,
       );

  final OnMutationCompleted$Mutation$GalleryAddImages? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$GalleryAddImages
    extends graphql.WatchQueryOptions<Mutation$GalleryAddImages> {
  WatchOptions$Mutation$GalleryAddImages({
    String? operationName,
    required Variables$Mutation$GalleryAddImages variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$GalleryAddImages? typedOptimisticResult,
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
         document: documentNodeMutationGalleryAddImages,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$GalleryAddImages,
       );
}

extension ClientExtension$Mutation$GalleryAddImages on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$GalleryAddImages>>
  mutate$GalleryAddImages(Options$Mutation$GalleryAddImages options) async =>
      await this.mutate(options);

  graphql.ObservableQuery<Mutation$GalleryAddImages>
  watchMutation$GalleryAddImages(
    WatchOptions$Mutation$GalleryAddImages options,
  ) => this.watchMutation(options);
}

class Mutation$GalleryAddImages$HookResult {
  Mutation$GalleryAddImages$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$GalleryAddImages runMutation;

  final graphql.QueryResult<Mutation$GalleryAddImages> result;
}

Mutation$GalleryAddImages$HookResult useMutation$GalleryAddImages([
  WidgetOptions$Mutation$GalleryAddImages? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$GalleryAddImages(),
  );
  return Mutation$GalleryAddImages$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$GalleryAddImages>
useWatchMutation$GalleryAddImages(
  WatchOptions$Mutation$GalleryAddImages options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$GalleryAddImages
    extends graphql.MutationOptions<Mutation$GalleryAddImages> {
  WidgetOptions$Mutation$GalleryAddImages({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$GalleryAddImages? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$GalleryAddImages? onCompleted,
    graphql.OnMutationUpdate<Mutation$GalleryAddImages>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$GalleryAddImages(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationGalleryAddImages,
         parserFn: _parserFn$Mutation$GalleryAddImages,
       );

  final OnMutationCompleted$Mutation$GalleryAddImages? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$GalleryAddImages =
    graphql.MultiSourceResult<Mutation$GalleryAddImages> Function(
      Variables$Mutation$GalleryAddImages, {
      Object? optimisticResult,
      Mutation$GalleryAddImages? typedOptimisticResult,
    });
typedef Builder$Mutation$GalleryAddImages = widgets.Widget Function(
  RunMutation$Mutation$GalleryAddImages,
  graphql.QueryResult<Mutation$GalleryAddImages>?,
);

class Mutation$GalleryAddImages$Widget
    extends graphql_flutter.Mutation<Mutation$GalleryAddImages> {
  Mutation$GalleryAddImages$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$GalleryAddImages? options,
    required Builder$Mutation$GalleryAddImages builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$GalleryAddImages(),
         builder: (run, result) => builder(
           (variables, {optimisticResult, typedOptimisticResult}) => run(
             variables.toJson(),
             optimisticResult:
                 optimisticResult ?? typedOptimisticResult?.toJson(),
           ),
           result,
         ),
       );
}

class Variables$Mutation$GalleryRemoveImages {
  factory Variables$Mutation$GalleryRemoveImages({
    required Input$GalleryRemoveInput input,
  }) => Variables$Mutation$GalleryRemoveImages._({r'input': input});

  Variables$Mutation$GalleryRemoveImages._(this._$data);

  factory Variables$Mutation$GalleryRemoveImages.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$GalleryRemoveInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$GalleryRemoveImages._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$GalleryRemoveInput get input =>
      (_$data['input'] as Input$GalleryRemoveInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$GalleryRemoveImages<
    Variables$Mutation$GalleryRemoveImages
  >
  get copyWith =>
      CopyWith$Variables$Mutation$GalleryRemoveImages(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$GalleryRemoveImages ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$input = input;
    final lOther$input = other.input;
    if (l$input != lOther$input) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$input = input;
    return Object.hashAll([l$input]);
  }
}

abstract class CopyWith$Variables$Mutation$GalleryRemoveImages<TRes> {
  factory CopyWith$Variables$Mutation$GalleryRemoveImages(
    Variables$Mutation$GalleryRemoveImages instance,
    TRes Function(Variables$Mutation$GalleryRemoveImages) then,
  ) = _CopyWithImpl$Variables$Mutation$GalleryRemoveImages;

  factory CopyWith$Variables$Mutation$GalleryRemoveImages.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$GalleryRemoveImages;

  TRes call({Input$GalleryRemoveInput? input});
}

class _CopyWithImpl$Variables$Mutation$GalleryRemoveImages<TRes>
    implements CopyWith$Variables$Mutation$GalleryRemoveImages<TRes> {
  _CopyWithImpl$Variables$Mutation$GalleryRemoveImages(
    this._instance,
    this._then,
  );

  final Variables$Mutation$GalleryRemoveImages _instance;

  final TRes Function(Variables$Mutation$GalleryRemoveImages) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$GalleryRemoveImages._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$GalleryRemoveInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$GalleryRemoveImages<TRes>
    implements CopyWith$Variables$Mutation$GalleryRemoveImages<TRes> {
  _CopyWithStubImpl$Variables$Mutation$GalleryRemoveImages(this._res);

  TRes _res;

  call({Input$GalleryRemoveInput? input}) => _res;
}

class Mutation$GalleryRemoveImages {
  Mutation$GalleryRemoveImages({
    required this.removeGalleryImages,
    this.$__typename = 'Mutation',
  });

  factory Mutation$GalleryRemoveImages.fromJson(Map<String, dynamic> json) {
    final l$removeGalleryImages = json['removeGalleryImages'];
    final l$$__typename = json['__typename'];
    return Mutation$GalleryRemoveImages(
      removeGalleryImages: (l$removeGalleryImages as bool),
      $__typename: (l$$__typename as String),
    );
  }

  final bool removeGalleryImages;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$removeGalleryImages = removeGalleryImages;
    _resultData['removeGalleryImages'] = l$removeGalleryImages;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$removeGalleryImages = removeGalleryImages;
    final l$$__typename = $__typename;
    return Object.hashAll([l$removeGalleryImages, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$GalleryRemoveImages ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$removeGalleryImages = removeGalleryImages;
    final lOther$removeGalleryImages = other.removeGalleryImages;
    if (l$removeGalleryImages != lOther$removeGalleryImages) {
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

extension UtilityExtension$Mutation$GalleryRemoveImages
    on Mutation$GalleryRemoveImages {
  CopyWith$Mutation$GalleryRemoveImages<Mutation$GalleryRemoveImages>
  get copyWith => CopyWith$Mutation$GalleryRemoveImages(this, (i) => i);
}

abstract class CopyWith$Mutation$GalleryRemoveImages<TRes> {
  factory CopyWith$Mutation$GalleryRemoveImages(
    Mutation$GalleryRemoveImages instance,
    TRes Function(Mutation$GalleryRemoveImages) then,
  ) = _CopyWithImpl$Mutation$GalleryRemoveImages;

  factory CopyWith$Mutation$GalleryRemoveImages.stub(TRes res) =
      _CopyWithStubImpl$Mutation$GalleryRemoveImages;

  TRes call({bool? removeGalleryImages, String? $__typename});
}

class _CopyWithImpl$Mutation$GalleryRemoveImages<TRes>
    implements CopyWith$Mutation$GalleryRemoveImages<TRes> {
  _CopyWithImpl$Mutation$GalleryRemoveImages(this._instance, this._then);

  final Mutation$GalleryRemoveImages _instance;

  final TRes Function(Mutation$GalleryRemoveImages) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? removeGalleryImages = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$GalleryRemoveImages(
      removeGalleryImages:
          removeGalleryImages == _undefined || removeGalleryImages == null
          ? _instance.removeGalleryImages
          : (removeGalleryImages as bool),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Mutation$GalleryRemoveImages<TRes>
    implements CopyWith$Mutation$GalleryRemoveImages<TRes> {
  _CopyWithStubImpl$Mutation$GalleryRemoveImages(this._res);

  TRes _res;

  call({bool? removeGalleryImages, String? $__typename}) => _res;
}

const documentNodeMutationGalleryRemoveImages = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'GalleryRemoveImages'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'GalleryRemoveInput'),
            isNonNull: true,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'removeGalleryImages'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'input'),
                value: VariableNode(name: NameNode(value: 'input')),
              ),
            ],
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
  ],
);
Mutation$GalleryRemoveImages _parserFn$Mutation$GalleryRemoveImages(
  Map<String, dynamic> data,
) => Mutation$GalleryRemoveImages.fromJson(data);
typedef OnMutationCompleted$Mutation$GalleryRemoveImages =
    FutureOr<void> Function(
      Map<String, dynamic>?,
      Mutation$GalleryRemoveImages?,
    );

class Options$Mutation$GalleryRemoveImages
    extends graphql.MutationOptions<Mutation$GalleryRemoveImages> {
  Options$Mutation$GalleryRemoveImages({
    String? operationName,
    required Variables$Mutation$GalleryRemoveImages variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$GalleryRemoveImages? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$GalleryRemoveImages? onCompleted,
    graphql.OnMutationUpdate<Mutation$GalleryRemoveImages>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$GalleryRemoveImages(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationGalleryRemoveImages,
         parserFn: _parserFn$Mutation$GalleryRemoveImages,
       );

  final OnMutationCompleted$Mutation$GalleryRemoveImages? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$GalleryRemoveImages
    extends graphql.WatchQueryOptions<Mutation$GalleryRemoveImages> {
  WatchOptions$Mutation$GalleryRemoveImages({
    String? operationName,
    required Variables$Mutation$GalleryRemoveImages variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$GalleryRemoveImages? typedOptimisticResult,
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
         document: documentNodeMutationGalleryRemoveImages,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$GalleryRemoveImages,
       );
}

extension ClientExtension$Mutation$GalleryRemoveImages
    on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$GalleryRemoveImages>>
  mutate$GalleryRemoveImages(
    Options$Mutation$GalleryRemoveImages options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$GalleryRemoveImages>
  watchMutation$GalleryRemoveImages(
    WatchOptions$Mutation$GalleryRemoveImages options,
  ) => this.watchMutation(options);
}

class Mutation$GalleryRemoveImages$HookResult {
  Mutation$GalleryRemoveImages$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$GalleryRemoveImages runMutation;

  final graphql.QueryResult<Mutation$GalleryRemoveImages> result;
}

Mutation$GalleryRemoveImages$HookResult useMutation$GalleryRemoveImages([
  WidgetOptions$Mutation$GalleryRemoveImages? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$GalleryRemoveImages(),
  );
  return Mutation$GalleryRemoveImages$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$GalleryRemoveImages>
useWatchMutation$GalleryRemoveImages(
  WatchOptions$Mutation$GalleryRemoveImages options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$GalleryRemoveImages
    extends graphql.MutationOptions<Mutation$GalleryRemoveImages> {
  WidgetOptions$Mutation$GalleryRemoveImages({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$GalleryRemoveImages? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$GalleryRemoveImages? onCompleted,
    graphql.OnMutationUpdate<Mutation$GalleryRemoveImages>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$GalleryRemoveImages(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationGalleryRemoveImages,
         parserFn: _parserFn$Mutation$GalleryRemoveImages,
       );

  final OnMutationCompleted$Mutation$GalleryRemoveImages? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$GalleryRemoveImages =
    graphql.MultiSourceResult<Mutation$GalleryRemoveImages> Function(
      Variables$Mutation$GalleryRemoveImages, {
      Object? optimisticResult,
      Mutation$GalleryRemoveImages? typedOptimisticResult,
    });
typedef Builder$Mutation$GalleryRemoveImages = widgets.Widget Function(
  RunMutation$Mutation$GalleryRemoveImages,
  graphql.QueryResult<Mutation$GalleryRemoveImages>?,
);

class Mutation$GalleryRemoveImages$Widget
    extends graphql_flutter.Mutation<Mutation$GalleryRemoveImages> {
  Mutation$GalleryRemoveImages$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$GalleryRemoveImages? options,
    required Builder$Mutation$GalleryRemoveImages builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$GalleryRemoveImages(),
         builder: (run, result) => builder(
           (variables, {optimisticResult, typedOptimisticResult}) => run(
             variables.toJson(),
             optimisticResult:
                 optimisticResult ?? typedOptimisticResult?.toJson(),
           ),
           result,
         ),
       );
}

class Variables$Mutation$GallerySetCover {
  factory Variables$Mutation$GallerySetCover({
    required Input$GallerySetCoverInput input,
  }) => Variables$Mutation$GallerySetCover._({r'input': input});

  Variables$Mutation$GallerySetCover._(this._$data);

  factory Variables$Mutation$GallerySetCover.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$GallerySetCoverInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$GallerySetCover._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$GallerySetCoverInput get input =>
      (_$data['input'] as Input$GallerySetCoverInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$GallerySetCover<
    Variables$Mutation$GallerySetCover
  >
  get copyWith => CopyWith$Variables$Mutation$GallerySetCover(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$GallerySetCover ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$input = input;
    final lOther$input = other.input;
    if (l$input != lOther$input) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$input = input;
    return Object.hashAll([l$input]);
  }
}

abstract class CopyWith$Variables$Mutation$GallerySetCover<TRes> {
  factory CopyWith$Variables$Mutation$GallerySetCover(
    Variables$Mutation$GallerySetCover instance,
    TRes Function(Variables$Mutation$GallerySetCover) then,
  ) = _CopyWithImpl$Variables$Mutation$GallerySetCover;

  factory CopyWith$Variables$Mutation$GallerySetCover.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$GallerySetCover;

  TRes call({Input$GallerySetCoverInput? input});
}

class _CopyWithImpl$Variables$Mutation$GallerySetCover<TRes>
    implements CopyWith$Variables$Mutation$GallerySetCover<TRes> {
  _CopyWithImpl$Variables$Mutation$GallerySetCover(this._instance, this._then);

  final Variables$Mutation$GallerySetCover _instance;

  final TRes Function(Variables$Mutation$GallerySetCover) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$GallerySetCover._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$GallerySetCoverInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$GallerySetCover<TRes>
    implements CopyWith$Variables$Mutation$GallerySetCover<TRes> {
  _CopyWithStubImpl$Variables$Mutation$GallerySetCover(this._res);

  TRes _res;

  call({Input$GallerySetCoverInput? input}) => _res;
}

class Mutation$GallerySetCover {
  Mutation$GallerySetCover({
    required this.setGalleryCover,
    this.$__typename = 'Mutation',
  });

  factory Mutation$GallerySetCover.fromJson(Map<String, dynamic> json) {
    final l$setGalleryCover = json['setGalleryCover'];
    final l$$__typename = json['__typename'];
    return Mutation$GallerySetCover(
      setGalleryCover: (l$setGalleryCover as bool),
      $__typename: (l$$__typename as String),
    );
  }

  final bool setGalleryCover;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$setGalleryCover = setGalleryCover;
    _resultData['setGalleryCover'] = l$setGalleryCover;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$setGalleryCover = setGalleryCover;
    final l$$__typename = $__typename;
    return Object.hashAll([l$setGalleryCover, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$GallerySetCover ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$setGalleryCover = setGalleryCover;
    final lOther$setGalleryCover = other.setGalleryCover;
    if (l$setGalleryCover != lOther$setGalleryCover) {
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

extension UtilityExtension$Mutation$GallerySetCover
    on Mutation$GallerySetCover {
  CopyWith$Mutation$GallerySetCover<Mutation$GallerySetCover> get copyWith =>
      CopyWith$Mutation$GallerySetCover(this, (i) => i);
}

abstract class CopyWith$Mutation$GallerySetCover<TRes> {
  factory CopyWith$Mutation$GallerySetCover(
    Mutation$GallerySetCover instance,
    TRes Function(Mutation$GallerySetCover) then,
  ) = _CopyWithImpl$Mutation$GallerySetCover;

  factory CopyWith$Mutation$GallerySetCover.stub(TRes res) =
      _CopyWithStubImpl$Mutation$GallerySetCover;

  TRes call({bool? setGalleryCover, String? $__typename});
}

class _CopyWithImpl$Mutation$GallerySetCover<TRes>
    implements CopyWith$Mutation$GallerySetCover<TRes> {
  _CopyWithImpl$Mutation$GallerySetCover(this._instance, this._then);

  final Mutation$GallerySetCover _instance;

  final TRes Function(Mutation$GallerySetCover) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? setGalleryCover = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$GallerySetCover(
      setGalleryCover: setGalleryCover == _undefined || setGalleryCover == null
          ? _instance.setGalleryCover
          : (setGalleryCover as bool),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Mutation$GallerySetCover<TRes>
    implements CopyWith$Mutation$GallerySetCover<TRes> {
  _CopyWithStubImpl$Mutation$GallerySetCover(this._res);

  TRes _res;

  call({bool? setGalleryCover, String? $__typename}) => _res;
}

const documentNodeMutationGallerySetCover = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'GallerySetCover'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'GallerySetCoverInput'),
            isNonNull: true,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'setGalleryCover'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'input'),
                value: VariableNode(name: NameNode(value: 'input')),
              ),
            ],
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
  ],
);
Mutation$GallerySetCover _parserFn$Mutation$GallerySetCover(
  Map<String, dynamic> data,
) => Mutation$GallerySetCover.fromJson(data);
typedef OnMutationCompleted$Mutation$GallerySetCover = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$GallerySetCover?,
);

class Options$Mutation$GallerySetCover
    extends graphql.MutationOptions<Mutation$GallerySetCover> {
  Options$Mutation$GallerySetCover({
    String? operationName,
    required Variables$Mutation$GallerySetCover variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$GallerySetCover? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$GallerySetCover? onCompleted,
    graphql.OnMutationUpdate<Mutation$GallerySetCover>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null ? null : _parserFn$Mutation$GallerySetCover(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationGallerySetCover,
         parserFn: _parserFn$Mutation$GallerySetCover,
       );

  final OnMutationCompleted$Mutation$GallerySetCover? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$GallerySetCover
    extends graphql.WatchQueryOptions<Mutation$GallerySetCover> {
  WatchOptions$Mutation$GallerySetCover({
    String? operationName,
    required Variables$Mutation$GallerySetCover variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$GallerySetCover? typedOptimisticResult,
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
         document: documentNodeMutationGallerySetCover,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$GallerySetCover,
       );
}

extension ClientExtension$Mutation$GallerySetCover on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$GallerySetCover>> mutate$GallerySetCover(
    Options$Mutation$GallerySetCover options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$GallerySetCover>
  watchMutation$GallerySetCover(
    WatchOptions$Mutation$GallerySetCover options,
  ) => this.watchMutation(options);
}

class Mutation$GallerySetCover$HookResult {
  Mutation$GallerySetCover$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$GallerySetCover runMutation;

  final graphql.QueryResult<Mutation$GallerySetCover> result;
}

Mutation$GallerySetCover$HookResult useMutation$GallerySetCover([
  WidgetOptions$Mutation$GallerySetCover? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$GallerySetCover(),
  );
  return Mutation$GallerySetCover$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$GallerySetCover>
useWatchMutation$GallerySetCover(
  WatchOptions$Mutation$GallerySetCover options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$GallerySetCover
    extends graphql.MutationOptions<Mutation$GallerySetCover> {
  WidgetOptions$Mutation$GallerySetCover({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$GallerySetCover? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$GallerySetCover? onCompleted,
    graphql.OnMutationUpdate<Mutation$GallerySetCover>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null ? null : _parserFn$Mutation$GallerySetCover(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationGallerySetCover,
         parserFn: _parserFn$Mutation$GallerySetCover,
       );

  final OnMutationCompleted$Mutation$GallerySetCover? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$GallerySetCover =
    graphql.MultiSourceResult<Mutation$GallerySetCover> Function(
      Variables$Mutation$GallerySetCover, {
      Object? optimisticResult,
      Mutation$GallerySetCover? typedOptimisticResult,
    });
typedef Builder$Mutation$GallerySetCover = widgets.Widget Function(
  RunMutation$Mutation$GallerySetCover,
  graphql.QueryResult<Mutation$GallerySetCover>?,
);

class Mutation$GallerySetCover$Widget
    extends graphql_flutter.Mutation<Mutation$GallerySetCover> {
  Mutation$GallerySetCover$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$GallerySetCover? options,
    required Builder$Mutation$GallerySetCover builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$GallerySetCover(),
         builder: (run, result) => builder(
           (variables, {optimisticResult, typedOptimisticResult}) => run(
             variables.toJson(),
             optimisticResult:
                 optimisticResult ?? typedOptimisticResult?.toJson(),
           ),
           result,
         ),
       );
}

class Variables$Mutation$GalleryResetCover {
  factory Variables$Mutation$GalleryResetCover({
    required Input$GalleryResetCoverInput input,
  }) => Variables$Mutation$GalleryResetCover._({r'input': input});

  Variables$Mutation$GalleryResetCover._(this._$data);

  factory Variables$Mutation$GalleryResetCover.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$GalleryResetCoverInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$GalleryResetCover._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$GalleryResetCoverInput get input =>
      (_$data['input'] as Input$GalleryResetCoverInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$GalleryResetCover<
    Variables$Mutation$GalleryResetCover
  >
  get copyWith => CopyWith$Variables$Mutation$GalleryResetCover(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$GalleryResetCover ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$input = input;
    final lOther$input = other.input;
    if (l$input != lOther$input) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$input = input;
    return Object.hashAll([l$input]);
  }
}

abstract class CopyWith$Variables$Mutation$GalleryResetCover<TRes> {
  factory CopyWith$Variables$Mutation$GalleryResetCover(
    Variables$Mutation$GalleryResetCover instance,
    TRes Function(Variables$Mutation$GalleryResetCover) then,
  ) = _CopyWithImpl$Variables$Mutation$GalleryResetCover;

  factory CopyWith$Variables$Mutation$GalleryResetCover.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$GalleryResetCover;

  TRes call({Input$GalleryResetCoverInput? input});
}

class _CopyWithImpl$Variables$Mutation$GalleryResetCover<TRes>
    implements CopyWith$Variables$Mutation$GalleryResetCover<TRes> {
  _CopyWithImpl$Variables$Mutation$GalleryResetCover(
    this._instance,
    this._then,
  );

  final Variables$Mutation$GalleryResetCover _instance;

  final TRes Function(Variables$Mutation$GalleryResetCover) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$GalleryResetCover._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$GalleryResetCoverInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$GalleryResetCover<TRes>
    implements CopyWith$Variables$Mutation$GalleryResetCover<TRes> {
  _CopyWithStubImpl$Variables$Mutation$GalleryResetCover(this._res);

  TRes _res;

  call({Input$GalleryResetCoverInput? input}) => _res;
}

class Mutation$GalleryResetCover {
  Mutation$GalleryResetCover({
    required this.resetGalleryCover,
    this.$__typename = 'Mutation',
  });

  factory Mutation$GalleryResetCover.fromJson(Map<String, dynamic> json) {
    final l$resetGalleryCover = json['resetGalleryCover'];
    final l$$__typename = json['__typename'];
    return Mutation$GalleryResetCover(
      resetGalleryCover: (l$resetGalleryCover as bool),
      $__typename: (l$$__typename as String),
    );
  }

  final bool resetGalleryCover;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$resetGalleryCover = resetGalleryCover;
    _resultData['resetGalleryCover'] = l$resetGalleryCover;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$resetGalleryCover = resetGalleryCover;
    final l$$__typename = $__typename;
    return Object.hashAll([l$resetGalleryCover, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$GalleryResetCover ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$resetGalleryCover = resetGalleryCover;
    final lOther$resetGalleryCover = other.resetGalleryCover;
    if (l$resetGalleryCover != lOther$resetGalleryCover) {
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

extension UtilityExtension$Mutation$GalleryResetCover
    on Mutation$GalleryResetCover {
  CopyWith$Mutation$GalleryResetCover<Mutation$GalleryResetCover>
  get copyWith => CopyWith$Mutation$GalleryResetCover(this, (i) => i);
}

abstract class CopyWith$Mutation$GalleryResetCover<TRes> {
  factory CopyWith$Mutation$GalleryResetCover(
    Mutation$GalleryResetCover instance,
    TRes Function(Mutation$GalleryResetCover) then,
  ) = _CopyWithImpl$Mutation$GalleryResetCover;

  factory CopyWith$Mutation$GalleryResetCover.stub(TRes res) =
      _CopyWithStubImpl$Mutation$GalleryResetCover;

  TRes call({bool? resetGalleryCover, String? $__typename});
}

class _CopyWithImpl$Mutation$GalleryResetCover<TRes>
    implements CopyWith$Mutation$GalleryResetCover<TRes> {
  _CopyWithImpl$Mutation$GalleryResetCover(this._instance, this._then);

  final Mutation$GalleryResetCover _instance;

  final TRes Function(Mutation$GalleryResetCover) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? resetGalleryCover = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$GalleryResetCover(
      resetGalleryCover:
          resetGalleryCover == _undefined || resetGalleryCover == null
          ? _instance.resetGalleryCover
          : (resetGalleryCover as bool),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Mutation$GalleryResetCover<TRes>
    implements CopyWith$Mutation$GalleryResetCover<TRes> {
  _CopyWithStubImpl$Mutation$GalleryResetCover(this._res);

  TRes _res;

  call({bool? resetGalleryCover, String? $__typename}) => _res;
}

const documentNodeMutationGalleryResetCover = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'GalleryResetCover'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'GalleryResetCoverInput'),
            isNonNull: true,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'resetGalleryCover'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'input'),
                value: VariableNode(name: NameNode(value: 'input')),
              ),
            ],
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
  ],
);
Mutation$GalleryResetCover _parserFn$Mutation$GalleryResetCover(
  Map<String, dynamic> data,
) => Mutation$GalleryResetCover.fromJson(data);
typedef OnMutationCompleted$Mutation$GalleryResetCover =
    FutureOr<void> Function(Map<String, dynamic>?, Mutation$GalleryResetCover?);

class Options$Mutation$GalleryResetCover
    extends graphql.MutationOptions<Mutation$GalleryResetCover> {
  Options$Mutation$GalleryResetCover({
    String? operationName,
    required Variables$Mutation$GalleryResetCover variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$GalleryResetCover? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$GalleryResetCover? onCompleted,
    graphql.OnMutationUpdate<Mutation$GalleryResetCover>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$GalleryResetCover(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationGalleryResetCover,
         parserFn: _parserFn$Mutation$GalleryResetCover,
       );

  final OnMutationCompleted$Mutation$GalleryResetCover? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$GalleryResetCover
    extends graphql.WatchQueryOptions<Mutation$GalleryResetCover> {
  WatchOptions$Mutation$GalleryResetCover({
    String? operationName,
    required Variables$Mutation$GalleryResetCover variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$GalleryResetCover? typedOptimisticResult,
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
         document: documentNodeMutationGalleryResetCover,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$GalleryResetCover,
       );
}

extension ClientExtension$Mutation$GalleryResetCover on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$GalleryResetCover>>
  mutate$GalleryResetCover(Options$Mutation$GalleryResetCover options) async =>
      await this.mutate(options);

  graphql.ObservableQuery<Mutation$GalleryResetCover>
  watchMutation$GalleryResetCover(
    WatchOptions$Mutation$GalleryResetCover options,
  ) => this.watchMutation(options);
}

class Mutation$GalleryResetCover$HookResult {
  Mutation$GalleryResetCover$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$GalleryResetCover runMutation;

  final graphql.QueryResult<Mutation$GalleryResetCover> result;
}

Mutation$GalleryResetCover$HookResult useMutation$GalleryResetCover([
  WidgetOptions$Mutation$GalleryResetCover? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$GalleryResetCover(),
  );
  return Mutation$GalleryResetCover$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$GalleryResetCover>
useWatchMutation$GalleryResetCover(
  WatchOptions$Mutation$GalleryResetCover options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$GalleryResetCover
    extends graphql.MutationOptions<Mutation$GalleryResetCover> {
  WidgetOptions$Mutation$GalleryResetCover({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$GalleryResetCover? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$GalleryResetCover? onCompleted,
    graphql.OnMutationUpdate<Mutation$GalleryResetCover>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$GalleryResetCover(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationGalleryResetCover,
         parserFn: _parserFn$Mutation$GalleryResetCover,
       );

  final OnMutationCompleted$Mutation$GalleryResetCover? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$GalleryResetCover =
    graphql.MultiSourceResult<Mutation$GalleryResetCover> Function(
      Variables$Mutation$GalleryResetCover, {
      Object? optimisticResult,
      Mutation$GalleryResetCover? typedOptimisticResult,
    });
typedef Builder$Mutation$GalleryResetCover = widgets.Widget Function(
  RunMutation$Mutation$GalleryResetCover,
  graphql.QueryResult<Mutation$GalleryResetCover>?,
);

class Mutation$GalleryResetCover$Widget
    extends graphql_flutter.Mutation<Mutation$GalleryResetCover> {
  Mutation$GalleryResetCover$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$GalleryResetCover? options,
    required Builder$Mutation$GalleryResetCover builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$GalleryResetCover(),
         builder: (run, result) => builder(
           (variables, {optimisticResult, typedOptimisticResult}) => run(
             variables.toJson(),
             optimisticResult:
                 optimisticResult ?? typedOptimisticResult?.toJson(),
           ),
           result,
         ),
       );
}

class Variables$Mutation$GalleryChapterCreate {
  factory Variables$Mutation$GalleryChapterCreate({
    required Input$GalleryChapterCreateInput input,
  }) => Variables$Mutation$GalleryChapterCreate._({r'input': input});

  Variables$Mutation$GalleryChapterCreate._(this._$data);

  factory Variables$Mutation$GalleryChapterCreate.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$GalleryChapterCreateInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$GalleryChapterCreate._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$GalleryChapterCreateInput get input =>
      (_$data['input'] as Input$GalleryChapterCreateInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$GalleryChapterCreate<
    Variables$Mutation$GalleryChapterCreate
  >
  get copyWith =>
      CopyWith$Variables$Mutation$GalleryChapterCreate(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$GalleryChapterCreate ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$input = input;
    final lOther$input = other.input;
    if (l$input != lOther$input) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$input = input;
    return Object.hashAll([l$input]);
  }
}

abstract class CopyWith$Variables$Mutation$GalleryChapterCreate<TRes> {
  factory CopyWith$Variables$Mutation$GalleryChapterCreate(
    Variables$Mutation$GalleryChapterCreate instance,
    TRes Function(Variables$Mutation$GalleryChapterCreate) then,
  ) = _CopyWithImpl$Variables$Mutation$GalleryChapterCreate;

  factory CopyWith$Variables$Mutation$GalleryChapterCreate.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$GalleryChapterCreate;

  TRes call({Input$GalleryChapterCreateInput? input});
}

class _CopyWithImpl$Variables$Mutation$GalleryChapterCreate<TRes>
    implements CopyWith$Variables$Mutation$GalleryChapterCreate<TRes> {
  _CopyWithImpl$Variables$Mutation$GalleryChapterCreate(
    this._instance,
    this._then,
  );

  final Variables$Mutation$GalleryChapterCreate _instance;

  final TRes Function(Variables$Mutation$GalleryChapterCreate) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$GalleryChapterCreate._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$GalleryChapterCreateInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$GalleryChapterCreate<TRes>
    implements CopyWith$Variables$Mutation$GalleryChapterCreate<TRes> {
  _CopyWithStubImpl$Variables$Mutation$GalleryChapterCreate(this._res);

  TRes _res;

  call({Input$GalleryChapterCreateInput? input}) => _res;
}

class Mutation$GalleryChapterCreate {
  Mutation$GalleryChapterCreate({
    this.galleryChapterCreate,
    this.$__typename = 'Mutation',
  });

  factory Mutation$GalleryChapterCreate.fromJson(Map<String, dynamic> json) {
    final l$galleryChapterCreate = json['galleryChapterCreate'];
    final l$$__typename = json['__typename'];
    return Mutation$GalleryChapterCreate(
      galleryChapterCreate: l$galleryChapterCreate == null
          ? null
          : Fragment$ChapterEdit.fromJson(
              (l$galleryChapterCreate as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Fragment$ChapterEdit? galleryChapterCreate;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$galleryChapterCreate = galleryChapterCreate;
    _resultData['galleryChapterCreate'] = l$galleryChapterCreate?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$galleryChapterCreate = galleryChapterCreate;
    final l$$__typename = $__typename;
    return Object.hashAll([l$galleryChapterCreate, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$GalleryChapterCreate ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$galleryChapterCreate = galleryChapterCreate;
    final lOther$galleryChapterCreate = other.galleryChapterCreate;
    if (l$galleryChapterCreate != lOther$galleryChapterCreate) {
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

extension UtilityExtension$Mutation$GalleryChapterCreate
    on Mutation$GalleryChapterCreate {
  CopyWith$Mutation$GalleryChapterCreate<Mutation$GalleryChapterCreate>
  get copyWith => CopyWith$Mutation$GalleryChapterCreate(this, (i) => i);
}

abstract class CopyWith$Mutation$GalleryChapterCreate<TRes> {
  factory CopyWith$Mutation$GalleryChapterCreate(
    Mutation$GalleryChapterCreate instance,
    TRes Function(Mutation$GalleryChapterCreate) then,
  ) = _CopyWithImpl$Mutation$GalleryChapterCreate;

  factory CopyWith$Mutation$GalleryChapterCreate.stub(TRes res) =
      _CopyWithStubImpl$Mutation$GalleryChapterCreate;

  TRes call({Fragment$ChapterEdit? galleryChapterCreate, String? $__typename});
  CopyWith$Fragment$ChapterEdit<TRes> get galleryChapterCreate;
}

class _CopyWithImpl$Mutation$GalleryChapterCreate<TRes>
    implements CopyWith$Mutation$GalleryChapterCreate<TRes> {
  _CopyWithImpl$Mutation$GalleryChapterCreate(this._instance, this._then);

  final Mutation$GalleryChapterCreate _instance;

  final TRes Function(Mutation$GalleryChapterCreate) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? galleryChapterCreate = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$GalleryChapterCreate(
      galleryChapterCreate: galleryChapterCreate == _undefined
          ? _instance.galleryChapterCreate
          : (galleryChapterCreate as Fragment$ChapterEdit?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$ChapterEdit<TRes> get galleryChapterCreate {
    final local$galleryChapterCreate = _instance.galleryChapterCreate;
    return local$galleryChapterCreate == null
        ? CopyWith$Fragment$ChapterEdit.stub(_then(_instance))
        : CopyWith$Fragment$ChapterEdit(
            local$galleryChapterCreate,
            (e) => call(galleryChapterCreate: e),
          );
  }
}

class _CopyWithStubImpl$Mutation$GalleryChapterCreate<TRes>
    implements CopyWith$Mutation$GalleryChapterCreate<TRes> {
  _CopyWithStubImpl$Mutation$GalleryChapterCreate(this._res);

  TRes _res;

  call({Fragment$ChapterEdit? galleryChapterCreate, String? $__typename}) =>
      _res;

  CopyWith$Fragment$ChapterEdit<TRes> get galleryChapterCreate =>
      CopyWith$Fragment$ChapterEdit.stub(_res);
}

const documentNodeMutationGalleryChapterCreate = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'GalleryChapterCreate'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'GalleryChapterCreateInput'),
            isNonNull: true,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'galleryChapterCreate'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'input'),
                value: VariableNode(name: NameNode(value: 'input')),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FragmentSpreadNode(
                  name: NameNode(value: 'ChapterEdit'),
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
    fragmentDefinitionChapterEdit,
  ],
);
Mutation$GalleryChapterCreate _parserFn$Mutation$GalleryChapterCreate(
  Map<String, dynamic> data,
) => Mutation$GalleryChapterCreate.fromJson(data);
typedef OnMutationCompleted$Mutation$GalleryChapterCreate =
    FutureOr<void> Function(
      Map<String, dynamic>?,
      Mutation$GalleryChapterCreate?,
    );

class Options$Mutation$GalleryChapterCreate
    extends graphql.MutationOptions<Mutation$GalleryChapterCreate> {
  Options$Mutation$GalleryChapterCreate({
    String? operationName,
    required Variables$Mutation$GalleryChapterCreate variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$GalleryChapterCreate? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$GalleryChapterCreate? onCompleted,
    graphql.OnMutationUpdate<Mutation$GalleryChapterCreate>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$GalleryChapterCreate(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationGalleryChapterCreate,
         parserFn: _parserFn$Mutation$GalleryChapterCreate,
       );

  final OnMutationCompleted$Mutation$GalleryChapterCreate?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$GalleryChapterCreate
    extends graphql.WatchQueryOptions<Mutation$GalleryChapterCreate> {
  WatchOptions$Mutation$GalleryChapterCreate({
    String? operationName,
    required Variables$Mutation$GalleryChapterCreate variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$GalleryChapterCreate? typedOptimisticResult,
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
         document: documentNodeMutationGalleryChapterCreate,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$GalleryChapterCreate,
       );
}

extension ClientExtension$Mutation$GalleryChapterCreate
    on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$GalleryChapterCreate>>
  mutate$GalleryChapterCreate(
    Options$Mutation$GalleryChapterCreate options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$GalleryChapterCreate>
  watchMutation$GalleryChapterCreate(
    WatchOptions$Mutation$GalleryChapterCreate options,
  ) => this.watchMutation(options);
}

class Mutation$GalleryChapterCreate$HookResult {
  Mutation$GalleryChapterCreate$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$GalleryChapterCreate runMutation;

  final graphql.QueryResult<Mutation$GalleryChapterCreate> result;
}

Mutation$GalleryChapterCreate$HookResult useMutation$GalleryChapterCreate([
  WidgetOptions$Mutation$GalleryChapterCreate? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$GalleryChapterCreate(),
  );
  return Mutation$GalleryChapterCreate$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$GalleryChapterCreate>
useWatchMutation$GalleryChapterCreate(
  WatchOptions$Mutation$GalleryChapterCreate options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$GalleryChapterCreate
    extends graphql.MutationOptions<Mutation$GalleryChapterCreate> {
  WidgetOptions$Mutation$GalleryChapterCreate({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$GalleryChapterCreate? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$GalleryChapterCreate? onCompleted,
    graphql.OnMutationUpdate<Mutation$GalleryChapterCreate>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$GalleryChapterCreate(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationGalleryChapterCreate,
         parserFn: _parserFn$Mutation$GalleryChapterCreate,
       );

  final OnMutationCompleted$Mutation$GalleryChapterCreate?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$GalleryChapterCreate =
    graphql.MultiSourceResult<Mutation$GalleryChapterCreate> Function(
      Variables$Mutation$GalleryChapterCreate, {
      Object? optimisticResult,
      Mutation$GalleryChapterCreate? typedOptimisticResult,
    });
typedef Builder$Mutation$GalleryChapterCreate = widgets.Widget Function(
  RunMutation$Mutation$GalleryChapterCreate,
  graphql.QueryResult<Mutation$GalleryChapterCreate>?,
);

class Mutation$GalleryChapterCreate$Widget
    extends graphql_flutter.Mutation<Mutation$GalleryChapterCreate> {
  Mutation$GalleryChapterCreate$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$GalleryChapterCreate? options,
    required Builder$Mutation$GalleryChapterCreate builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$GalleryChapterCreate(),
         builder: (run, result) => builder(
           (variables, {optimisticResult, typedOptimisticResult}) => run(
             variables.toJson(),
             optimisticResult:
                 optimisticResult ?? typedOptimisticResult?.toJson(),
           ),
           result,
         ),
       );
}

class Variables$Mutation$GalleryChapterUpdate {
  factory Variables$Mutation$GalleryChapterUpdate({
    required Input$GalleryChapterUpdateInput input,
  }) => Variables$Mutation$GalleryChapterUpdate._({r'input': input});

  Variables$Mutation$GalleryChapterUpdate._(this._$data);

  factory Variables$Mutation$GalleryChapterUpdate.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$GalleryChapterUpdateInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$GalleryChapterUpdate._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$GalleryChapterUpdateInput get input =>
      (_$data['input'] as Input$GalleryChapterUpdateInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$GalleryChapterUpdate<
    Variables$Mutation$GalleryChapterUpdate
  >
  get copyWith =>
      CopyWith$Variables$Mutation$GalleryChapterUpdate(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$GalleryChapterUpdate ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$input = input;
    final lOther$input = other.input;
    if (l$input != lOther$input) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$input = input;
    return Object.hashAll([l$input]);
  }
}

abstract class CopyWith$Variables$Mutation$GalleryChapterUpdate<TRes> {
  factory CopyWith$Variables$Mutation$GalleryChapterUpdate(
    Variables$Mutation$GalleryChapterUpdate instance,
    TRes Function(Variables$Mutation$GalleryChapterUpdate) then,
  ) = _CopyWithImpl$Variables$Mutation$GalleryChapterUpdate;

  factory CopyWith$Variables$Mutation$GalleryChapterUpdate.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$GalleryChapterUpdate;

  TRes call({Input$GalleryChapterUpdateInput? input});
}

class _CopyWithImpl$Variables$Mutation$GalleryChapterUpdate<TRes>
    implements CopyWith$Variables$Mutation$GalleryChapterUpdate<TRes> {
  _CopyWithImpl$Variables$Mutation$GalleryChapterUpdate(
    this._instance,
    this._then,
  );

  final Variables$Mutation$GalleryChapterUpdate _instance;

  final TRes Function(Variables$Mutation$GalleryChapterUpdate) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$GalleryChapterUpdate._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$GalleryChapterUpdateInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$GalleryChapterUpdate<TRes>
    implements CopyWith$Variables$Mutation$GalleryChapterUpdate<TRes> {
  _CopyWithStubImpl$Variables$Mutation$GalleryChapterUpdate(this._res);

  TRes _res;

  call({Input$GalleryChapterUpdateInput? input}) => _res;
}

class Mutation$GalleryChapterUpdate {
  Mutation$GalleryChapterUpdate({
    this.galleryChapterUpdate,
    this.$__typename = 'Mutation',
  });

  factory Mutation$GalleryChapterUpdate.fromJson(Map<String, dynamic> json) {
    final l$galleryChapterUpdate = json['galleryChapterUpdate'];
    final l$$__typename = json['__typename'];
    return Mutation$GalleryChapterUpdate(
      galleryChapterUpdate: l$galleryChapterUpdate == null
          ? null
          : Fragment$ChapterEdit.fromJson(
              (l$galleryChapterUpdate as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Fragment$ChapterEdit? galleryChapterUpdate;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$galleryChapterUpdate = galleryChapterUpdate;
    _resultData['galleryChapterUpdate'] = l$galleryChapterUpdate?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$galleryChapterUpdate = galleryChapterUpdate;
    final l$$__typename = $__typename;
    return Object.hashAll([l$galleryChapterUpdate, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$GalleryChapterUpdate ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$galleryChapterUpdate = galleryChapterUpdate;
    final lOther$galleryChapterUpdate = other.galleryChapterUpdate;
    if (l$galleryChapterUpdate != lOther$galleryChapterUpdate) {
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

extension UtilityExtension$Mutation$GalleryChapterUpdate
    on Mutation$GalleryChapterUpdate {
  CopyWith$Mutation$GalleryChapterUpdate<Mutation$GalleryChapterUpdate>
  get copyWith => CopyWith$Mutation$GalleryChapterUpdate(this, (i) => i);
}

abstract class CopyWith$Mutation$GalleryChapterUpdate<TRes> {
  factory CopyWith$Mutation$GalleryChapterUpdate(
    Mutation$GalleryChapterUpdate instance,
    TRes Function(Mutation$GalleryChapterUpdate) then,
  ) = _CopyWithImpl$Mutation$GalleryChapterUpdate;

  factory CopyWith$Mutation$GalleryChapterUpdate.stub(TRes res) =
      _CopyWithStubImpl$Mutation$GalleryChapterUpdate;

  TRes call({Fragment$ChapterEdit? galleryChapterUpdate, String? $__typename});
  CopyWith$Fragment$ChapterEdit<TRes> get galleryChapterUpdate;
}

class _CopyWithImpl$Mutation$GalleryChapterUpdate<TRes>
    implements CopyWith$Mutation$GalleryChapterUpdate<TRes> {
  _CopyWithImpl$Mutation$GalleryChapterUpdate(this._instance, this._then);

  final Mutation$GalleryChapterUpdate _instance;

  final TRes Function(Mutation$GalleryChapterUpdate) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? galleryChapterUpdate = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$GalleryChapterUpdate(
      galleryChapterUpdate: galleryChapterUpdate == _undefined
          ? _instance.galleryChapterUpdate
          : (galleryChapterUpdate as Fragment$ChapterEdit?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$ChapterEdit<TRes> get galleryChapterUpdate {
    final local$galleryChapterUpdate = _instance.galleryChapterUpdate;
    return local$galleryChapterUpdate == null
        ? CopyWith$Fragment$ChapterEdit.stub(_then(_instance))
        : CopyWith$Fragment$ChapterEdit(
            local$galleryChapterUpdate,
            (e) => call(galleryChapterUpdate: e),
          );
  }
}

class _CopyWithStubImpl$Mutation$GalleryChapterUpdate<TRes>
    implements CopyWith$Mutation$GalleryChapterUpdate<TRes> {
  _CopyWithStubImpl$Mutation$GalleryChapterUpdate(this._res);

  TRes _res;

  call({Fragment$ChapterEdit? galleryChapterUpdate, String? $__typename}) =>
      _res;

  CopyWith$Fragment$ChapterEdit<TRes> get galleryChapterUpdate =>
      CopyWith$Fragment$ChapterEdit.stub(_res);
}

const documentNodeMutationGalleryChapterUpdate = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'GalleryChapterUpdate'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'GalleryChapterUpdateInput'),
            isNonNull: true,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'galleryChapterUpdate'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'input'),
                value: VariableNode(name: NameNode(value: 'input')),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FragmentSpreadNode(
                  name: NameNode(value: 'ChapterEdit'),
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
    fragmentDefinitionChapterEdit,
  ],
);
Mutation$GalleryChapterUpdate _parserFn$Mutation$GalleryChapterUpdate(
  Map<String, dynamic> data,
) => Mutation$GalleryChapterUpdate.fromJson(data);
typedef OnMutationCompleted$Mutation$GalleryChapterUpdate =
    FutureOr<void> Function(
      Map<String, dynamic>?,
      Mutation$GalleryChapterUpdate?,
    );

class Options$Mutation$GalleryChapterUpdate
    extends graphql.MutationOptions<Mutation$GalleryChapterUpdate> {
  Options$Mutation$GalleryChapterUpdate({
    String? operationName,
    required Variables$Mutation$GalleryChapterUpdate variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$GalleryChapterUpdate? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$GalleryChapterUpdate? onCompleted,
    graphql.OnMutationUpdate<Mutation$GalleryChapterUpdate>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$GalleryChapterUpdate(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationGalleryChapterUpdate,
         parserFn: _parserFn$Mutation$GalleryChapterUpdate,
       );

  final OnMutationCompleted$Mutation$GalleryChapterUpdate?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$GalleryChapterUpdate
    extends graphql.WatchQueryOptions<Mutation$GalleryChapterUpdate> {
  WatchOptions$Mutation$GalleryChapterUpdate({
    String? operationName,
    required Variables$Mutation$GalleryChapterUpdate variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$GalleryChapterUpdate? typedOptimisticResult,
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
         document: documentNodeMutationGalleryChapterUpdate,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$GalleryChapterUpdate,
       );
}

extension ClientExtension$Mutation$GalleryChapterUpdate
    on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$GalleryChapterUpdate>>
  mutate$GalleryChapterUpdate(
    Options$Mutation$GalleryChapterUpdate options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$GalleryChapterUpdate>
  watchMutation$GalleryChapterUpdate(
    WatchOptions$Mutation$GalleryChapterUpdate options,
  ) => this.watchMutation(options);
}

class Mutation$GalleryChapterUpdate$HookResult {
  Mutation$GalleryChapterUpdate$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$GalleryChapterUpdate runMutation;

  final graphql.QueryResult<Mutation$GalleryChapterUpdate> result;
}

Mutation$GalleryChapterUpdate$HookResult useMutation$GalleryChapterUpdate([
  WidgetOptions$Mutation$GalleryChapterUpdate? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$GalleryChapterUpdate(),
  );
  return Mutation$GalleryChapterUpdate$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$GalleryChapterUpdate>
useWatchMutation$GalleryChapterUpdate(
  WatchOptions$Mutation$GalleryChapterUpdate options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$GalleryChapterUpdate
    extends graphql.MutationOptions<Mutation$GalleryChapterUpdate> {
  WidgetOptions$Mutation$GalleryChapterUpdate({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$GalleryChapterUpdate? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$GalleryChapterUpdate? onCompleted,
    graphql.OnMutationUpdate<Mutation$GalleryChapterUpdate>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$GalleryChapterUpdate(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationGalleryChapterUpdate,
         parserFn: _parserFn$Mutation$GalleryChapterUpdate,
       );

  final OnMutationCompleted$Mutation$GalleryChapterUpdate?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$GalleryChapterUpdate =
    graphql.MultiSourceResult<Mutation$GalleryChapterUpdate> Function(
      Variables$Mutation$GalleryChapterUpdate, {
      Object? optimisticResult,
      Mutation$GalleryChapterUpdate? typedOptimisticResult,
    });
typedef Builder$Mutation$GalleryChapterUpdate = widgets.Widget Function(
  RunMutation$Mutation$GalleryChapterUpdate,
  graphql.QueryResult<Mutation$GalleryChapterUpdate>?,
);

class Mutation$GalleryChapterUpdate$Widget
    extends graphql_flutter.Mutation<Mutation$GalleryChapterUpdate> {
  Mutation$GalleryChapterUpdate$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$GalleryChapterUpdate? options,
    required Builder$Mutation$GalleryChapterUpdate builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$GalleryChapterUpdate(),
         builder: (run, result) => builder(
           (variables, {optimisticResult, typedOptimisticResult}) => run(
             variables.toJson(),
             optimisticResult:
                 optimisticResult ?? typedOptimisticResult?.toJson(),
           ),
           result,
         ),
       );
}

class Variables$Mutation$GalleryChapterDestroy {
  factory Variables$Mutation$GalleryChapterDestroy({required String id}) =>
      Variables$Mutation$GalleryChapterDestroy._({r'id': id});

  Variables$Mutation$GalleryChapterDestroy._(this._$data);

  factory Variables$Mutation$GalleryChapterDestroy.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    return Variables$Mutation$GalleryChapterDestroy._(result$data);
  }

  Map<String, dynamic> _$data;

  String get id => (_$data['id'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = l$id;
    return result$data;
  }

  CopyWith$Variables$Mutation$GalleryChapterDestroy<
    Variables$Mutation$GalleryChapterDestroy
  >
  get copyWith =>
      CopyWith$Variables$Mutation$GalleryChapterDestroy(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$GalleryChapterDestroy ||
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

abstract class CopyWith$Variables$Mutation$GalleryChapterDestroy<TRes> {
  factory CopyWith$Variables$Mutation$GalleryChapterDestroy(
    Variables$Mutation$GalleryChapterDestroy instance,
    TRes Function(Variables$Mutation$GalleryChapterDestroy) then,
  ) = _CopyWithImpl$Variables$Mutation$GalleryChapterDestroy;

  factory CopyWith$Variables$Mutation$GalleryChapterDestroy.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$GalleryChapterDestroy;

  TRes call({String? id});
}

class _CopyWithImpl$Variables$Mutation$GalleryChapterDestroy<TRes>
    implements CopyWith$Variables$Mutation$GalleryChapterDestroy<TRes> {
  _CopyWithImpl$Variables$Mutation$GalleryChapterDestroy(
    this._instance,
    this._then,
  );

  final Variables$Mutation$GalleryChapterDestroy _instance;

  final TRes Function(Variables$Mutation$GalleryChapterDestroy) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined}) => _then(
    Variables$Mutation$GalleryChapterDestroy._({
      ..._instance._$data,
      if (id != _undefined && id != null) 'id': (id as String),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$GalleryChapterDestroy<TRes>
    implements CopyWith$Variables$Mutation$GalleryChapterDestroy<TRes> {
  _CopyWithStubImpl$Variables$Mutation$GalleryChapterDestroy(this._res);

  TRes _res;

  call({String? id}) => _res;
}

class Mutation$GalleryChapterDestroy {
  Mutation$GalleryChapterDestroy({
    required this.galleryChapterDestroy,
    this.$__typename = 'Mutation',
  });

  factory Mutation$GalleryChapterDestroy.fromJson(Map<String, dynamic> json) {
    final l$galleryChapterDestroy = json['galleryChapterDestroy'];
    final l$$__typename = json['__typename'];
    return Mutation$GalleryChapterDestroy(
      galleryChapterDestroy: (l$galleryChapterDestroy as bool),
      $__typename: (l$$__typename as String),
    );
  }

  final bool galleryChapterDestroy;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$galleryChapterDestroy = galleryChapterDestroy;
    _resultData['galleryChapterDestroy'] = l$galleryChapterDestroy;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$galleryChapterDestroy = galleryChapterDestroy;
    final l$$__typename = $__typename;
    return Object.hashAll([l$galleryChapterDestroy, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$GalleryChapterDestroy ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$galleryChapterDestroy = galleryChapterDestroy;
    final lOther$galleryChapterDestroy = other.galleryChapterDestroy;
    if (l$galleryChapterDestroy != lOther$galleryChapterDestroy) {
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

extension UtilityExtension$Mutation$GalleryChapterDestroy
    on Mutation$GalleryChapterDestroy {
  CopyWith$Mutation$GalleryChapterDestroy<Mutation$GalleryChapterDestroy>
  get copyWith => CopyWith$Mutation$GalleryChapterDestroy(this, (i) => i);
}

abstract class CopyWith$Mutation$GalleryChapterDestroy<TRes> {
  factory CopyWith$Mutation$GalleryChapterDestroy(
    Mutation$GalleryChapterDestroy instance,
    TRes Function(Mutation$GalleryChapterDestroy) then,
  ) = _CopyWithImpl$Mutation$GalleryChapterDestroy;

  factory CopyWith$Mutation$GalleryChapterDestroy.stub(TRes res) =
      _CopyWithStubImpl$Mutation$GalleryChapterDestroy;

  TRes call({bool? galleryChapterDestroy, String? $__typename});
}

class _CopyWithImpl$Mutation$GalleryChapterDestroy<TRes>
    implements CopyWith$Mutation$GalleryChapterDestroy<TRes> {
  _CopyWithImpl$Mutation$GalleryChapterDestroy(this._instance, this._then);

  final Mutation$GalleryChapterDestroy _instance;

  final TRes Function(Mutation$GalleryChapterDestroy) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? galleryChapterDestroy = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$GalleryChapterDestroy(
      galleryChapterDestroy:
          galleryChapterDestroy == _undefined || galleryChapterDestroy == null
          ? _instance.galleryChapterDestroy
          : (galleryChapterDestroy as bool),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Mutation$GalleryChapterDestroy<TRes>
    implements CopyWith$Mutation$GalleryChapterDestroy<TRes> {
  _CopyWithStubImpl$Mutation$GalleryChapterDestroy(this._res);

  TRes _res;

  call({bool? galleryChapterDestroy, String? $__typename}) => _res;
}

const documentNodeMutationGalleryChapterDestroy = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'GalleryChapterDestroy'),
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
            name: NameNode(value: 'galleryChapterDestroy'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'id'),
                value: VariableNode(name: NameNode(value: 'id')),
              ),
            ],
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
  ],
);
Mutation$GalleryChapterDestroy _parserFn$Mutation$GalleryChapterDestroy(
  Map<String, dynamic> data,
) => Mutation$GalleryChapterDestroy.fromJson(data);
typedef OnMutationCompleted$Mutation$GalleryChapterDestroy =
    FutureOr<void> Function(
      Map<String, dynamic>?,
      Mutation$GalleryChapterDestroy?,
    );

class Options$Mutation$GalleryChapterDestroy
    extends graphql.MutationOptions<Mutation$GalleryChapterDestroy> {
  Options$Mutation$GalleryChapterDestroy({
    String? operationName,
    required Variables$Mutation$GalleryChapterDestroy variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$GalleryChapterDestroy? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$GalleryChapterDestroy? onCompleted,
    graphql.OnMutationUpdate<Mutation$GalleryChapterDestroy>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$GalleryChapterDestroy(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationGalleryChapterDestroy,
         parserFn: _parserFn$Mutation$GalleryChapterDestroy,
       );

  final OnMutationCompleted$Mutation$GalleryChapterDestroy?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$GalleryChapterDestroy
    extends graphql.WatchQueryOptions<Mutation$GalleryChapterDestroy> {
  WatchOptions$Mutation$GalleryChapterDestroy({
    String? operationName,
    required Variables$Mutation$GalleryChapterDestroy variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$GalleryChapterDestroy? typedOptimisticResult,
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
         document: documentNodeMutationGalleryChapterDestroy,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$GalleryChapterDestroy,
       );
}

extension ClientExtension$Mutation$GalleryChapterDestroy
    on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$GalleryChapterDestroy>>
  mutate$GalleryChapterDestroy(
    Options$Mutation$GalleryChapterDestroy options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$GalleryChapterDestroy>
  watchMutation$GalleryChapterDestroy(
    WatchOptions$Mutation$GalleryChapterDestroy options,
  ) => this.watchMutation(options);
}

class Mutation$GalleryChapterDestroy$HookResult {
  Mutation$GalleryChapterDestroy$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$GalleryChapterDestroy runMutation;

  final graphql.QueryResult<Mutation$GalleryChapterDestroy> result;
}

Mutation$GalleryChapterDestroy$HookResult useMutation$GalleryChapterDestroy([
  WidgetOptions$Mutation$GalleryChapterDestroy? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$GalleryChapterDestroy(),
  );
  return Mutation$GalleryChapterDestroy$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$GalleryChapterDestroy>
useWatchMutation$GalleryChapterDestroy(
  WatchOptions$Mutation$GalleryChapterDestroy options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$GalleryChapterDestroy
    extends graphql.MutationOptions<Mutation$GalleryChapterDestroy> {
  WidgetOptions$Mutation$GalleryChapterDestroy({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$GalleryChapterDestroy? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$GalleryChapterDestroy? onCompleted,
    graphql.OnMutationUpdate<Mutation$GalleryChapterDestroy>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$GalleryChapterDestroy(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationGalleryChapterDestroy,
         parserFn: _parserFn$Mutation$GalleryChapterDestroy,
       );

  final OnMutationCompleted$Mutation$GalleryChapterDestroy?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$GalleryChapterDestroy =
    graphql.MultiSourceResult<Mutation$GalleryChapterDestroy> Function(
      Variables$Mutation$GalleryChapterDestroy, {
      Object? optimisticResult,
      Mutation$GalleryChapterDestroy? typedOptimisticResult,
    });
typedef Builder$Mutation$GalleryChapterDestroy = widgets.Widget Function(
  RunMutation$Mutation$GalleryChapterDestroy,
  graphql.QueryResult<Mutation$GalleryChapterDestroy>?,
);

class Mutation$GalleryChapterDestroy$Widget
    extends graphql_flutter.Mutation<Mutation$GalleryChapterDestroy> {
  Mutation$GalleryChapterDestroy$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$GalleryChapterDestroy? options,
    required Builder$Mutation$GalleryChapterDestroy builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$GalleryChapterDestroy(),
         builder: (run, result) => builder(
           (variables, {optimisticResult, typedOptimisticResult}) => run(
             variables.toJson(),
             optimisticResult:
                 optimisticResult ?? typedOptimisticResult?.toJson(),
           ),
           result,
         ),
       );
}

class Variables$Query$GroupOrder {
  factory Variables$Query$GroupOrder({required String id}) =>
      Variables$Query$GroupOrder._({r'id': id});

  Variables$Query$GroupOrder._(this._$data);

  factory Variables$Query$GroupOrder.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    return Variables$Query$GroupOrder._(result$data);
  }

  Map<String, dynamic> _$data;

  String get id => (_$data['id'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = l$id;
    return result$data;
  }

  CopyWith$Variables$Query$GroupOrder<Variables$Query$GroupOrder>
  get copyWith => CopyWith$Variables$Query$GroupOrder(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$GroupOrder ||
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

abstract class CopyWith$Variables$Query$GroupOrder<TRes> {
  factory CopyWith$Variables$Query$GroupOrder(
    Variables$Query$GroupOrder instance,
    TRes Function(Variables$Query$GroupOrder) then,
  ) = _CopyWithImpl$Variables$Query$GroupOrder;

  factory CopyWith$Variables$Query$GroupOrder.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$GroupOrder;

  TRes call({String? id});
}

class _CopyWithImpl$Variables$Query$GroupOrder<TRes>
    implements CopyWith$Variables$Query$GroupOrder<TRes> {
  _CopyWithImpl$Variables$Query$GroupOrder(this._instance, this._then);

  final Variables$Query$GroupOrder _instance;

  final TRes Function(Variables$Query$GroupOrder) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined}) => _then(
    Variables$Query$GroupOrder._({
      ..._instance._$data,
      if (id != _undefined && id != null) 'id': (id as String),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$GroupOrder<TRes>
    implements CopyWith$Variables$Query$GroupOrder<TRes> {
  _CopyWithStubImpl$Variables$Query$GroupOrder(this._res);

  TRes _res;

  call({String? id}) => _res;
}

class Query$GroupOrder {
  Query$GroupOrder({this.findGroup, this.$__typename = 'Query'});

  factory Query$GroupOrder.fromJson(Map<String, dynamic> json) {
    final l$findGroup = json['findGroup'];
    final l$$__typename = json['__typename'];
    return Query$GroupOrder(
      findGroup: l$findGroup == null
          ? null
          : Query$GroupOrder$findGroup.fromJson(
              (l$findGroup as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$GroupOrder$findGroup? findGroup;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findGroup = findGroup;
    _resultData['findGroup'] = l$findGroup?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findGroup = findGroup;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findGroup, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$GroupOrder || runtimeType != other.runtimeType) {
      return false;
    }
    final l$findGroup = findGroup;
    final lOther$findGroup = other.findGroup;
    if (l$findGroup != lOther$findGroup) {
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

extension UtilityExtension$Query$GroupOrder on Query$GroupOrder {
  CopyWith$Query$GroupOrder<Query$GroupOrder> get copyWith =>
      CopyWith$Query$GroupOrder(this, (i) => i);
}

abstract class CopyWith$Query$GroupOrder<TRes> {
  factory CopyWith$Query$GroupOrder(
    Query$GroupOrder instance,
    TRes Function(Query$GroupOrder) then,
  ) = _CopyWithImpl$Query$GroupOrder;

  factory CopyWith$Query$GroupOrder.stub(TRes res) =
      _CopyWithStubImpl$Query$GroupOrder;

  TRes call({Query$GroupOrder$findGroup? findGroup, String? $__typename});
  CopyWith$Query$GroupOrder$findGroup<TRes> get findGroup;
}

class _CopyWithImpl$Query$GroupOrder<TRes>
    implements CopyWith$Query$GroupOrder<TRes> {
  _CopyWithImpl$Query$GroupOrder(this._instance, this._then);

  final Query$GroupOrder _instance;

  final TRes Function(Query$GroupOrder) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findGroup = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$GroupOrder(
      findGroup: findGroup == _undefined
          ? _instance.findGroup
          : (findGroup as Query$GroupOrder$findGroup?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$GroupOrder$findGroup<TRes> get findGroup {
    final local$findGroup = _instance.findGroup;
    return local$findGroup == null
        ? CopyWith$Query$GroupOrder$findGroup.stub(_then(_instance))
        : CopyWith$Query$GroupOrder$findGroup(
            local$findGroup,
            (e) => call(findGroup: e),
          );
  }
}

class _CopyWithStubImpl$Query$GroupOrder<TRes>
    implements CopyWith$Query$GroupOrder<TRes> {
  _CopyWithStubImpl$Query$GroupOrder(this._res);

  TRes _res;

  call({Query$GroupOrder$findGroup? findGroup, String? $__typename}) => _res;

  CopyWith$Query$GroupOrder$findGroup<TRes> get findGroup =>
      CopyWith$Query$GroupOrder$findGroup.stub(_res);
}

const documentNodeQueryGroupOrder = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'GroupOrder'),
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
            name: NameNode(value: 'findGroup'),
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
                        name: NameNode(value: 'date'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'files'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: SelectionSetNode(
                          selections: [
                            FieldNode(
                              name: NameNode(value: 'basename'),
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
                        name: NameNode(value: 'paths'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: SelectionSetNode(
                          selections: [
                            FieldNode(
                              name: NameNode(value: 'screenshot'),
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
                        name: NameNode(value: 'groups'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: SelectionSetNode(
                          selections: [
                            FieldNode(
                              name: NameNode(value: 'scene_index'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(value: 'group'),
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
                FieldNode(
                  name: NameNode(value: 'sub_groups'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FieldNode(
                        name: NameNode(value: 'description'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'group'),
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
Query$GroupOrder _parserFn$Query$GroupOrder(Map<String, dynamic> data) =>
    Query$GroupOrder.fromJson(data);
typedef OnQueryComplete$Query$GroupOrder = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$GroupOrder?,
);

class Options$Query$GroupOrder extends graphql.QueryOptions<Query$GroupOrder> {
  Options$Query$GroupOrder({
    String? operationName,
    required Variables$Query$GroupOrder variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$GroupOrder? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$GroupOrder? onComplete,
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
                 data == null ? null : _parserFn$Query$GroupOrder(data),
               ),
         onError: onError,
         document: documentNodeQueryGroupOrder,
         parserFn: _parserFn$Query$GroupOrder,
       );

  final OnQueryComplete$Query$GroupOrder? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$GroupOrder
    extends graphql.WatchQueryOptions<Query$GroupOrder> {
  WatchOptions$Query$GroupOrder({
    String? operationName,
    required Variables$Query$GroupOrder variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$GroupOrder? typedOptimisticResult,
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
         document: documentNodeQueryGroupOrder,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$GroupOrder,
       );
}

class FetchMoreOptions$Query$GroupOrder extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$GroupOrder({
    required graphql.UpdateQuery updateQuery,
    required Variables$Query$GroupOrder variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables.toJson(),
         document: documentNodeQueryGroupOrder,
       );
}

extension ClientExtension$Query$GroupOrder on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$GroupOrder>> query$GroupOrder(
    Options$Query$GroupOrder options,
  ) async => await this.query(options);

  graphql.ObservableQuery<Query$GroupOrder> watchQuery$GroupOrder(
    WatchOptions$Query$GroupOrder options,
  ) => this.watchQuery(options);

  void writeQuery$GroupOrder({
    required Query$GroupOrder data,
    required Variables$Query$GroupOrder variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryGroupOrder),
      variables: variables.toJson(),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$GroupOrder? readQuery$GroupOrder({
    required Variables$Query$GroupOrder variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryGroupOrder),
        variables: variables.toJson(),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$GroupOrder.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$GroupOrder> useQuery$GroupOrder(
  Options$Query$GroupOrder options,
) => graphql_flutter.useQuery(options);
graphql.ObservableQuery<Query$GroupOrder> useWatchQuery$GroupOrder(
  WatchOptions$Query$GroupOrder options,
) => graphql_flutter.useWatchQuery(options);

class Query$GroupOrder$Widget extends graphql_flutter.Query<Query$GroupOrder> {
  Query$GroupOrder$Widget({
    widgets.Key? key,
    required Options$Query$GroupOrder options,
    required graphql_flutter.QueryBuilder<Query$GroupOrder> builder,
  }) : super(key: key, options: options, builder: builder);
}

class Query$GroupOrder$findGroup {
  Query$GroupOrder$findGroup({
    required this.id,
    required this.name,
    required this.scenes,
    required this.sub_groups,
    this.$__typename = 'Group',
  });

  factory Query$GroupOrder$findGroup.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$scenes = json['scenes'];
    final l$sub_groups = json['sub_groups'];
    final l$$__typename = json['__typename'];
    return Query$GroupOrder$findGroup(
      id: (l$id as String),
      name: (l$name as String),
      scenes: (l$scenes as List<dynamic>)
          .map(
            (e) => Query$GroupOrder$findGroup$scenes.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      sub_groups: (l$sub_groups as List<dynamic>)
          .map(
            (e) => Query$GroupOrder$findGroup$sub_groups.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String name;

  final List<Query$GroupOrder$findGroup$scenes> scenes;

  final List<Query$GroupOrder$findGroup$sub_groups> sub_groups;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$name = name;
    _resultData['name'] = l$name;
    final l$scenes = scenes;
    _resultData['scenes'] = l$scenes.map((e) => e.toJson()).toList();
    final l$sub_groups = sub_groups;
    _resultData['sub_groups'] = l$sub_groups.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$name = name;
    final l$scenes = scenes;
    final l$sub_groups = sub_groups;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$name,
      Object.hashAll(l$scenes.map((v) => v)),
      Object.hashAll(l$sub_groups.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$GroupOrder$findGroup ||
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
    final l$sub_groups = sub_groups;
    final lOther$sub_groups = other.sub_groups;
    if (l$sub_groups.length != lOther$sub_groups.length) {
      return false;
    }
    for (int i = 0; i < l$sub_groups.length; i++) {
      final l$sub_groups$entry = l$sub_groups[i];
      final lOther$sub_groups$entry = lOther$sub_groups[i];
      if (l$sub_groups$entry != lOther$sub_groups$entry) {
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

extension UtilityExtension$Query$GroupOrder$findGroup
    on Query$GroupOrder$findGroup {
  CopyWith$Query$GroupOrder$findGroup<Query$GroupOrder$findGroup>
  get copyWith => CopyWith$Query$GroupOrder$findGroup(this, (i) => i);
}

abstract class CopyWith$Query$GroupOrder$findGroup<TRes> {
  factory CopyWith$Query$GroupOrder$findGroup(
    Query$GroupOrder$findGroup instance,
    TRes Function(Query$GroupOrder$findGroup) then,
  ) = _CopyWithImpl$Query$GroupOrder$findGroup;

  factory CopyWith$Query$GroupOrder$findGroup.stub(TRes res) =
      _CopyWithStubImpl$Query$GroupOrder$findGroup;

  TRes call({
    String? id,
    String? name,
    List<Query$GroupOrder$findGroup$scenes>? scenes,
    List<Query$GroupOrder$findGroup$sub_groups>? sub_groups,
    String? $__typename,
  });
  TRes scenes(
    Iterable<Query$GroupOrder$findGroup$scenes> Function(
      Iterable<
        CopyWith$Query$GroupOrder$findGroup$scenes<
          Query$GroupOrder$findGroup$scenes
        >
      >,
    )
    _fn,
  );
  TRes sub_groups(
    Iterable<Query$GroupOrder$findGroup$sub_groups> Function(
      Iterable<
        CopyWith$Query$GroupOrder$findGroup$sub_groups<
          Query$GroupOrder$findGroup$sub_groups
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$GroupOrder$findGroup<TRes>
    implements CopyWith$Query$GroupOrder$findGroup<TRes> {
  _CopyWithImpl$Query$GroupOrder$findGroup(this._instance, this._then);

  final Query$GroupOrder$findGroup _instance;

  final TRes Function(Query$GroupOrder$findGroup) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? scenes = _undefined,
    Object? sub_groups = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$GroupOrder$findGroup(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      name: name == _undefined || name == null
          ? _instance.name
          : (name as String),
      scenes: scenes == _undefined || scenes == null
          ? _instance.scenes
          : (scenes as List<Query$GroupOrder$findGroup$scenes>),
      sub_groups: sub_groups == _undefined || sub_groups == null
          ? _instance.sub_groups
          : (sub_groups as List<Query$GroupOrder$findGroup$sub_groups>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes scenes(
    Iterable<Query$GroupOrder$findGroup$scenes> Function(
      Iterable<
        CopyWith$Query$GroupOrder$findGroup$scenes<
          Query$GroupOrder$findGroup$scenes
        >
      >,
    )
    _fn,
  ) => call(
    scenes: _fn(
      _instance.scenes.map(
        (e) => CopyWith$Query$GroupOrder$findGroup$scenes(e, (i) => i),
      ),
    ).toList(),
  );

  TRes sub_groups(
    Iterable<Query$GroupOrder$findGroup$sub_groups> Function(
      Iterable<
        CopyWith$Query$GroupOrder$findGroup$sub_groups<
          Query$GroupOrder$findGroup$sub_groups
        >
      >,
    )
    _fn,
  ) => call(
    sub_groups: _fn(
      _instance.sub_groups.map(
        (e) => CopyWith$Query$GroupOrder$findGroup$sub_groups(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$GroupOrder$findGroup<TRes>
    implements CopyWith$Query$GroupOrder$findGroup<TRes> {
  _CopyWithStubImpl$Query$GroupOrder$findGroup(this._res);

  TRes _res;

  call({
    String? id,
    String? name,
    List<Query$GroupOrder$findGroup$scenes>? scenes,
    List<Query$GroupOrder$findGroup$sub_groups>? sub_groups,
    String? $__typename,
  }) => _res;

  scenes(_fn) => _res;

  sub_groups(_fn) => _res;
}

class Query$GroupOrder$findGroup$scenes {
  Query$GroupOrder$findGroup$scenes({
    required this.id,
    this.title,
    this.date,
    required this.files,
    required this.paths,
    required this.groups,
    this.$__typename = 'Scene',
  });

  factory Query$GroupOrder$findGroup$scenes.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$title = json['title'];
    final l$date = json['date'];
    final l$files = json['files'];
    final l$paths = json['paths'];
    final l$groups = json['groups'];
    final l$$__typename = json['__typename'];
    return Query$GroupOrder$findGroup$scenes(
      id: (l$id as String),
      title: (l$title as String?),
      date: (l$date as String?),
      files: (l$files as List<dynamic>)
          .map(
            (e) => Query$GroupOrder$findGroup$scenes$files.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      paths: Query$GroupOrder$findGroup$scenes$paths.fromJson(
        (l$paths as Map<String, dynamic>),
      ),
      groups: (l$groups as List<dynamic>)
          .map(
            (e) => Query$GroupOrder$findGroup$scenes$groups.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String? title;

  final String? date;

  final List<Query$GroupOrder$findGroup$scenes$files> files;

  final Query$GroupOrder$findGroup$scenes$paths paths;

  final List<Query$GroupOrder$findGroup$scenes$groups> groups;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$title = title;
    _resultData['title'] = l$title;
    final l$date = date;
    _resultData['date'] = l$date;
    final l$files = files;
    _resultData['files'] = l$files.map((e) => e.toJson()).toList();
    final l$paths = paths;
    _resultData['paths'] = l$paths.toJson();
    final l$groups = groups;
    _resultData['groups'] = l$groups.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$title = title;
    final l$date = date;
    final l$files = files;
    final l$paths = paths;
    final l$groups = groups;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$title,
      l$date,
      Object.hashAll(l$files.map((v) => v)),
      l$paths,
      Object.hashAll(l$groups.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$GroupOrder$findGroup$scenes ||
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
    final l$date = date;
    final lOther$date = other.date;
    if (l$date != lOther$date) {
      return false;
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
    final l$paths = paths;
    final lOther$paths = other.paths;
    if (l$paths != lOther$paths) {
      return false;
    }
    final l$groups = groups;
    final lOther$groups = other.groups;
    if (l$groups.length != lOther$groups.length) {
      return false;
    }
    for (int i = 0; i < l$groups.length; i++) {
      final l$groups$entry = l$groups[i];
      final lOther$groups$entry = lOther$groups[i];
      if (l$groups$entry != lOther$groups$entry) {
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

extension UtilityExtension$Query$GroupOrder$findGroup$scenes
    on Query$GroupOrder$findGroup$scenes {
  CopyWith$Query$GroupOrder$findGroup$scenes<Query$GroupOrder$findGroup$scenes>
  get copyWith => CopyWith$Query$GroupOrder$findGroup$scenes(this, (i) => i);
}

abstract class CopyWith$Query$GroupOrder$findGroup$scenes<TRes> {
  factory CopyWith$Query$GroupOrder$findGroup$scenes(
    Query$GroupOrder$findGroup$scenes instance,
    TRes Function(Query$GroupOrder$findGroup$scenes) then,
  ) = _CopyWithImpl$Query$GroupOrder$findGroup$scenes;

  factory CopyWith$Query$GroupOrder$findGroup$scenes.stub(TRes res) =
      _CopyWithStubImpl$Query$GroupOrder$findGroup$scenes;

  TRes call({
    String? id,
    String? title,
    String? date,
    List<Query$GroupOrder$findGroup$scenes$files>? files,
    Query$GroupOrder$findGroup$scenes$paths? paths,
    List<Query$GroupOrder$findGroup$scenes$groups>? groups,
    String? $__typename,
  });
  TRes files(
    Iterable<Query$GroupOrder$findGroup$scenes$files> Function(
      Iterable<
        CopyWith$Query$GroupOrder$findGroup$scenes$files<
          Query$GroupOrder$findGroup$scenes$files
        >
      >,
    )
    _fn,
  );
  CopyWith$Query$GroupOrder$findGroup$scenes$paths<TRes> get paths;
  TRes groups(
    Iterable<Query$GroupOrder$findGroup$scenes$groups> Function(
      Iterable<
        CopyWith$Query$GroupOrder$findGroup$scenes$groups<
          Query$GroupOrder$findGroup$scenes$groups
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$GroupOrder$findGroup$scenes<TRes>
    implements CopyWith$Query$GroupOrder$findGroup$scenes<TRes> {
  _CopyWithImpl$Query$GroupOrder$findGroup$scenes(this._instance, this._then);

  final Query$GroupOrder$findGroup$scenes _instance;

  final TRes Function(Query$GroupOrder$findGroup$scenes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? title = _undefined,
    Object? date = _undefined,
    Object? files = _undefined,
    Object? paths = _undefined,
    Object? groups = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$GroupOrder$findGroup$scenes(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      title: title == _undefined ? _instance.title : (title as String?),
      date: date == _undefined ? _instance.date : (date as String?),
      files: files == _undefined || files == null
          ? _instance.files
          : (files as List<Query$GroupOrder$findGroup$scenes$files>),
      paths: paths == _undefined || paths == null
          ? _instance.paths
          : (paths as Query$GroupOrder$findGroup$scenes$paths),
      groups: groups == _undefined || groups == null
          ? _instance.groups
          : (groups as List<Query$GroupOrder$findGroup$scenes$groups>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes files(
    Iterable<Query$GroupOrder$findGroup$scenes$files> Function(
      Iterable<
        CopyWith$Query$GroupOrder$findGroup$scenes$files<
          Query$GroupOrder$findGroup$scenes$files
        >
      >,
    )
    _fn,
  ) => call(
    files: _fn(
      _instance.files.map(
        (e) => CopyWith$Query$GroupOrder$findGroup$scenes$files(e, (i) => i),
      ),
    ).toList(),
  );

  CopyWith$Query$GroupOrder$findGroup$scenes$paths<TRes> get paths {
    final local$paths = _instance.paths;
    return CopyWith$Query$GroupOrder$findGroup$scenes$paths(
      local$paths,
      (e) => call(paths: e),
    );
  }

  TRes groups(
    Iterable<Query$GroupOrder$findGroup$scenes$groups> Function(
      Iterable<
        CopyWith$Query$GroupOrder$findGroup$scenes$groups<
          Query$GroupOrder$findGroup$scenes$groups
        >
      >,
    )
    _fn,
  ) => call(
    groups: _fn(
      _instance.groups.map(
        (e) => CopyWith$Query$GroupOrder$findGroup$scenes$groups(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$GroupOrder$findGroup$scenes<TRes>
    implements CopyWith$Query$GroupOrder$findGroup$scenes<TRes> {
  _CopyWithStubImpl$Query$GroupOrder$findGroup$scenes(this._res);

  TRes _res;

  call({
    String? id,
    String? title,
    String? date,
    List<Query$GroupOrder$findGroup$scenes$files>? files,
    Query$GroupOrder$findGroup$scenes$paths? paths,
    List<Query$GroupOrder$findGroup$scenes$groups>? groups,
    String? $__typename,
  }) => _res;

  files(_fn) => _res;

  CopyWith$Query$GroupOrder$findGroup$scenes$paths<TRes> get paths =>
      CopyWith$Query$GroupOrder$findGroup$scenes$paths.stub(_res);

  groups(_fn) => _res;
}

class Query$GroupOrder$findGroup$scenes$files {
  Query$GroupOrder$findGroup$scenes$files({
    required this.basename,
    this.$__typename = 'VideoFile',
  });

  factory Query$GroupOrder$findGroup$scenes$files.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$basename = json['basename'];
    final l$$__typename = json['__typename'];
    return Query$GroupOrder$findGroup$scenes$files(
      basename: (l$basename as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String basename;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$basename = basename;
    _resultData['basename'] = l$basename;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$basename = basename;
    final l$$__typename = $__typename;
    return Object.hashAll([l$basename, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$GroupOrder$findGroup$scenes$files ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$basename = basename;
    final lOther$basename = other.basename;
    if (l$basename != lOther$basename) {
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

extension UtilityExtension$Query$GroupOrder$findGroup$scenes$files
    on Query$GroupOrder$findGroup$scenes$files {
  CopyWith$Query$GroupOrder$findGroup$scenes$files<
    Query$GroupOrder$findGroup$scenes$files
  >
  get copyWith =>
      CopyWith$Query$GroupOrder$findGroup$scenes$files(this, (i) => i);
}

abstract class CopyWith$Query$GroupOrder$findGroup$scenes$files<TRes> {
  factory CopyWith$Query$GroupOrder$findGroup$scenes$files(
    Query$GroupOrder$findGroup$scenes$files instance,
    TRes Function(Query$GroupOrder$findGroup$scenes$files) then,
  ) = _CopyWithImpl$Query$GroupOrder$findGroup$scenes$files;

  factory CopyWith$Query$GroupOrder$findGroup$scenes$files.stub(TRes res) =
      _CopyWithStubImpl$Query$GroupOrder$findGroup$scenes$files;

  TRes call({String? basename, String? $__typename});
}

class _CopyWithImpl$Query$GroupOrder$findGroup$scenes$files<TRes>
    implements CopyWith$Query$GroupOrder$findGroup$scenes$files<TRes> {
  _CopyWithImpl$Query$GroupOrder$findGroup$scenes$files(
    this._instance,
    this._then,
  );

  final Query$GroupOrder$findGroup$scenes$files _instance;

  final TRes Function(Query$GroupOrder$findGroup$scenes$files) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? basename = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$GroupOrder$findGroup$scenes$files(
      basename: basename == _undefined || basename == null
          ? _instance.basename
          : (basename as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$GroupOrder$findGroup$scenes$files<TRes>
    implements CopyWith$Query$GroupOrder$findGroup$scenes$files<TRes> {
  _CopyWithStubImpl$Query$GroupOrder$findGroup$scenes$files(this._res);

  TRes _res;

  call({String? basename, String? $__typename}) => _res;
}

class Query$GroupOrder$findGroup$scenes$paths {
  Query$GroupOrder$findGroup$scenes$paths({
    this.screenshot,
    this.$__typename = 'ScenePathsType',
  });

  factory Query$GroupOrder$findGroup$scenes$paths.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$screenshot = json['screenshot'];
    final l$$__typename = json['__typename'];
    return Query$GroupOrder$findGroup$scenes$paths(
      screenshot: (l$screenshot as String?),
      $__typename: (l$$__typename as String),
    );
  }

  final String? screenshot;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$screenshot = screenshot;
    _resultData['screenshot'] = l$screenshot;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$screenshot = screenshot;
    final l$$__typename = $__typename;
    return Object.hashAll([l$screenshot, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$GroupOrder$findGroup$scenes$paths ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$screenshot = screenshot;
    final lOther$screenshot = other.screenshot;
    if (l$screenshot != lOther$screenshot) {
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

extension UtilityExtension$Query$GroupOrder$findGroup$scenes$paths
    on Query$GroupOrder$findGroup$scenes$paths {
  CopyWith$Query$GroupOrder$findGroup$scenes$paths<
    Query$GroupOrder$findGroup$scenes$paths
  >
  get copyWith =>
      CopyWith$Query$GroupOrder$findGroup$scenes$paths(this, (i) => i);
}

abstract class CopyWith$Query$GroupOrder$findGroup$scenes$paths<TRes> {
  factory CopyWith$Query$GroupOrder$findGroup$scenes$paths(
    Query$GroupOrder$findGroup$scenes$paths instance,
    TRes Function(Query$GroupOrder$findGroup$scenes$paths) then,
  ) = _CopyWithImpl$Query$GroupOrder$findGroup$scenes$paths;

  factory CopyWith$Query$GroupOrder$findGroup$scenes$paths.stub(TRes res) =
      _CopyWithStubImpl$Query$GroupOrder$findGroup$scenes$paths;

  TRes call({String? screenshot, String? $__typename});
}

class _CopyWithImpl$Query$GroupOrder$findGroup$scenes$paths<TRes>
    implements CopyWith$Query$GroupOrder$findGroup$scenes$paths<TRes> {
  _CopyWithImpl$Query$GroupOrder$findGroup$scenes$paths(
    this._instance,
    this._then,
  );

  final Query$GroupOrder$findGroup$scenes$paths _instance;

  final TRes Function(Query$GroupOrder$findGroup$scenes$paths) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? screenshot = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$GroupOrder$findGroup$scenes$paths(
      screenshot: screenshot == _undefined
          ? _instance.screenshot
          : (screenshot as String?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$GroupOrder$findGroup$scenes$paths<TRes>
    implements CopyWith$Query$GroupOrder$findGroup$scenes$paths<TRes> {
  _CopyWithStubImpl$Query$GroupOrder$findGroup$scenes$paths(this._res);

  TRes _res;

  call({String? screenshot, String? $__typename}) => _res;
}

class Query$GroupOrder$findGroup$scenes$groups {
  Query$GroupOrder$findGroup$scenes$groups({
    this.scene_index,
    required this.group,
    this.$__typename = 'SceneGroup',
  });

  factory Query$GroupOrder$findGroup$scenes$groups.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$scene_index = json['scene_index'];
    final l$group = json['group'];
    final l$$__typename = json['__typename'];
    return Query$GroupOrder$findGroup$scenes$groups(
      scene_index: (l$scene_index as int?),
      group: Query$GroupOrder$findGroup$scenes$groups$group.fromJson(
        (l$group as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final int? scene_index;

  final Query$GroupOrder$findGroup$scenes$groups$group group;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$scene_index = scene_index;
    _resultData['scene_index'] = l$scene_index;
    final l$group = group;
    _resultData['group'] = l$group.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$scene_index = scene_index;
    final l$group = group;
    final l$$__typename = $__typename;
    return Object.hashAll([l$scene_index, l$group, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$GroupOrder$findGroup$scenes$groups ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$scene_index = scene_index;
    final lOther$scene_index = other.scene_index;
    if (l$scene_index != lOther$scene_index) {
      return false;
    }
    final l$group = group;
    final lOther$group = other.group;
    if (l$group != lOther$group) {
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

extension UtilityExtension$Query$GroupOrder$findGroup$scenes$groups
    on Query$GroupOrder$findGroup$scenes$groups {
  CopyWith$Query$GroupOrder$findGroup$scenes$groups<
    Query$GroupOrder$findGroup$scenes$groups
  >
  get copyWith =>
      CopyWith$Query$GroupOrder$findGroup$scenes$groups(this, (i) => i);
}

abstract class CopyWith$Query$GroupOrder$findGroup$scenes$groups<TRes> {
  factory CopyWith$Query$GroupOrder$findGroup$scenes$groups(
    Query$GroupOrder$findGroup$scenes$groups instance,
    TRes Function(Query$GroupOrder$findGroup$scenes$groups) then,
  ) = _CopyWithImpl$Query$GroupOrder$findGroup$scenes$groups;

  factory CopyWith$Query$GroupOrder$findGroup$scenes$groups.stub(TRes res) =
      _CopyWithStubImpl$Query$GroupOrder$findGroup$scenes$groups;

  TRes call({
    int? scene_index,
    Query$GroupOrder$findGroup$scenes$groups$group? group,
    String? $__typename,
  });
  CopyWith$Query$GroupOrder$findGroup$scenes$groups$group<TRes> get group;
}

class _CopyWithImpl$Query$GroupOrder$findGroup$scenes$groups<TRes>
    implements CopyWith$Query$GroupOrder$findGroup$scenes$groups<TRes> {
  _CopyWithImpl$Query$GroupOrder$findGroup$scenes$groups(
    this._instance,
    this._then,
  );

  final Query$GroupOrder$findGroup$scenes$groups _instance;

  final TRes Function(Query$GroupOrder$findGroup$scenes$groups) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? scene_index = _undefined,
    Object? group = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$GroupOrder$findGroup$scenes$groups(
      scene_index: scene_index == _undefined
          ? _instance.scene_index
          : (scene_index as int?),
      group: group == _undefined || group == null
          ? _instance.group
          : (group as Query$GroupOrder$findGroup$scenes$groups$group),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$GroupOrder$findGroup$scenes$groups$group<TRes> get group {
    final local$group = _instance.group;
    return CopyWith$Query$GroupOrder$findGroup$scenes$groups$group(
      local$group,
      (e) => call(group: e),
    );
  }
}

class _CopyWithStubImpl$Query$GroupOrder$findGroup$scenes$groups<TRes>
    implements CopyWith$Query$GroupOrder$findGroup$scenes$groups<TRes> {
  _CopyWithStubImpl$Query$GroupOrder$findGroup$scenes$groups(this._res);

  TRes _res;

  call({
    int? scene_index,
    Query$GroupOrder$findGroup$scenes$groups$group? group,
    String? $__typename,
  }) => _res;

  CopyWith$Query$GroupOrder$findGroup$scenes$groups$group<TRes> get group =>
      CopyWith$Query$GroupOrder$findGroup$scenes$groups$group.stub(_res);
}

class Query$GroupOrder$findGroup$scenes$groups$group {
  Query$GroupOrder$findGroup$scenes$groups$group({
    required this.id,
    this.$__typename = 'Group',
  });

  factory Query$GroupOrder$findGroup$scenes$groups$group.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Query$GroupOrder$findGroup$scenes$groups$group(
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
    if (other is! Query$GroupOrder$findGroup$scenes$groups$group ||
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

extension UtilityExtension$Query$GroupOrder$findGroup$scenes$groups$group
    on Query$GroupOrder$findGroup$scenes$groups$group {
  CopyWith$Query$GroupOrder$findGroup$scenes$groups$group<
    Query$GroupOrder$findGroup$scenes$groups$group
  >
  get copyWith =>
      CopyWith$Query$GroupOrder$findGroup$scenes$groups$group(this, (i) => i);
}

abstract class CopyWith$Query$GroupOrder$findGroup$scenes$groups$group<TRes> {
  factory CopyWith$Query$GroupOrder$findGroup$scenes$groups$group(
    Query$GroupOrder$findGroup$scenes$groups$group instance,
    TRes Function(Query$GroupOrder$findGroup$scenes$groups$group) then,
  ) = _CopyWithImpl$Query$GroupOrder$findGroup$scenes$groups$group;

  factory CopyWith$Query$GroupOrder$findGroup$scenes$groups$group.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$GroupOrder$findGroup$scenes$groups$group;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Query$GroupOrder$findGroup$scenes$groups$group<TRes>
    implements CopyWith$Query$GroupOrder$findGroup$scenes$groups$group<TRes> {
  _CopyWithImpl$Query$GroupOrder$findGroup$scenes$groups$group(
    this._instance,
    this._then,
  );

  final Query$GroupOrder$findGroup$scenes$groups$group _instance;

  final TRes Function(Query$GroupOrder$findGroup$scenes$groups$group) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$GroupOrder$findGroup$scenes$groups$group(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Query$GroupOrder$findGroup$scenes$groups$group<TRes>
    implements CopyWith$Query$GroupOrder$findGroup$scenes$groups$group<TRes> {
  _CopyWithStubImpl$Query$GroupOrder$findGroup$scenes$groups$group(this._res);

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}

class Query$GroupOrder$findGroup$sub_groups {
  Query$GroupOrder$findGroup$sub_groups({
    this.description,
    required this.group,
    this.$__typename = 'GroupDescription',
  });

  factory Query$GroupOrder$findGroup$sub_groups.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$description = json['description'];
    final l$group = json['group'];
    final l$$__typename = json['__typename'];
    return Query$GroupOrder$findGroup$sub_groups(
      description: (l$description as String?),
      group: Query$GroupOrder$findGroup$sub_groups$group.fromJson(
        (l$group as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final String? description;

  final Query$GroupOrder$findGroup$sub_groups$group group;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$description = description;
    _resultData['description'] = l$description;
    final l$group = group;
    _resultData['group'] = l$group.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$description = description;
    final l$group = group;
    final l$$__typename = $__typename;
    return Object.hashAll([l$description, l$group, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$GroupOrder$findGroup$sub_groups ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$description = description;
    final lOther$description = other.description;
    if (l$description != lOther$description) {
      return false;
    }
    final l$group = group;
    final lOther$group = other.group;
    if (l$group != lOther$group) {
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

extension UtilityExtension$Query$GroupOrder$findGroup$sub_groups
    on Query$GroupOrder$findGroup$sub_groups {
  CopyWith$Query$GroupOrder$findGroup$sub_groups<
    Query$GroupOrder$findGroup$sub_groups
  >
  get copyWith =>
      CopyWith$Query$GroupOrder$findGroup$sub_groups(this, (i) => i);
}

abstract class CopyWith$Query$GroupOrder$findGroup$sub_groups<TRes> {
  factory CopyWith$Query$GroupOrder$findGroup$sub_groups(
    Query$GroupOrder$findGroup$sub_groups instance,
    TRes Function(Query$GroupOrder$findGroup$sub_groups) then,
  ) = _CopyWithImpl$Query$GroupOrder$findGroup$sub_groups;

  factory CopyWith$Query$GroupOrder$findGroup$sub_groups.stub(TRes res) =
      _CopyWithStubImpl$Query$GroupOrder$findGroup$sub_groups;

  TRes call({
    String? description,
    Query$GroupOrder$findGroup$sub_groups$group? group,
    String? $__typename,
  });
  CopyWith$Query$GroupOrder$findGroup$sub_groups$group<TRes> get group;
}

class _CopyWithImpl$Query$GroupOrder$findGroup$sub_groups<TRes>
    implements CopyWith$Query$GroupOrder$findGroup$sub_groups<TRes> {
  _CopyWithImpl$Query$GroupOrder$findGroup$sub_groups(
    this._instance,
    this._then,
  );

  final Query$GroupOrder$findGroup$sub_groups _instance;

  final TRes Function(Query$GroupOrder$findGroup$sub_groups) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? description = _undefined,
    Object? group = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$GroupOrder$findGroup$sub_groups(
      description: description == _undefined
          ? _instance.description
          : (description as String?),
      group: group == _undefined || group == null
          ? _instance.group
          : (group as Query$GroupOrder$findGroup$sub_groups$group),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$GroupOrder$findGroup$sub_groups$group<TRes> get group {
    final local$group = _instance.group;
    return CopyWith$Query$GroupOrder$findGroup$sub_groups$group(
      local$group,
      (e) => call(group: e),
    );
  }
}

class _CopyWithStubImpl$Query$GroupOrder$findGroup$sub_groups<TRes>
    implements CopyWith$Query$GroupOrder$findGroup$sub_groups<TRes> {
  _CopyWithStubImpl$Query$GroupOrder$findGroup$sub_groups(this._res);

  TRes _res;

  call({
    String? description,
    Query$GroupOrder$findGroup$sub_groups$group? group,
    String? $__typename,
  }) => _res;

  CopyWith$Query$GroupOrder$findGroup$sub_groups$group<TRes> get group =>
      CopyWith$Query$GroupOrder$findGroup$sub_groups$group.stub(_res);
}

class Query$GroupOrder$findGroup$sub_groups$group {
  Query$GroupOrder$findGroup$sub_groups$group({
    required this.id,
    required this.name,
    this.$__typename = 'Group',
  });

  factory Query$GroupOrder$findGroup$sub_groups$group.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    return Query$GroupOrder$findGroup$sub_groups$group(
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
    if (other is! Query$GroupOrder$findGroup$sub_groups$group ||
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

extension UtilityExtension$Query$GroupOrder$findGroup$sub_groups$group
    on Query$GroupOrder$findGroup$sub_groups$group {
  CopyWith$Query$GroupOrder$findGroup$sub_groups$group<
    Query$GroupOrder$findGroup$sub_groups$group
  >
  get copyWith =>
      CopyWith$Query$GroupOrder$findGroup$sub_groups$group(this, (i) => i);
}

abstract class CopyWith$Query$GroupOrder$findGroup$sub_groups$group<TRes> {
  factory CopyWith$Query$GroupOrder$findGroup$sub_groups$group(
    Query$GroupOrder$findGroup$sub_groups$group instance,
    TRes Function(Query$GroupOrder$findGroup$sub_groups$group) then,
  ) = _CopyWithImpl$Query$GroupOrder$findGroup$sub_groups$group;

  factory CopyWith$Query$GroupOrder$findGroup$sub_groups$group.stub(TRes res) =
      _CopyWithStubImpl$Query$GroupOrder$findGroup$sub_groups$group;

  TRes call({String? id, String? name, String? $__typename});
}

class _CopyWithImpl$Query$GroupOrder$findGroup$sub_groups$group<TRes>
    implements CopyWith$Query$GroupOrder$findGroup$sub_groups$group<TRes> {
  _CopyWithImpl$Query$GroupOrder$findGroup$sub_groups$group(
    this._instance,
    this._then,
  );

  final Query$GroupOrder$findGroup$sub_groups$group _instance;

  final TRes Function(Query$GroupOrder$findGroup$sub_groups$group) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$GroupOrder$findGroup$sub_groups$group(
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

class _CopyWithStubImpl$Query$GroupOrder$findGroup$sub_groups$group<TRes>
    implements CopyWith$Query$GroupOrder$findGroup$sub_groups$group<TRes> {
  _CopyWithStubImpl$Query$GroupOrder$findGroup$sub_groups$group(this._res);

  TRes _res;

  call({String? id, String? name, String? $__typename}) => _res;
}

class Variables$Mutation$GroupScenesUpdate {
  factory Variables$Mutation$GroupScenesUpdate({
    required List<Input$SceneUpdateInput> input,
  }) => Variables$Mutation$GroupScenesUpdate._({r'input': input});

  Variables$Mutation$GroupScenesUpdate._(this._$data);

  factory Variables$Mutation$GroupScenesUpdate.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = (l$input as List<dynamic>)
        .map(
          (e) => Input$SceneUpdateInput.fromJson((e as Map<String, dynamic>)),
        )
        .toList();
    return Variables$Mutation$GroupScenesUpdate._(result$data);
  }

  Map<String, dynamic> _$data;

  List<Input$SceneUpdateInput> get input =>
      (_$data['input'] as List<Input$SceneUpdateInput>);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.map((e) => e.toJson()).toList();
    return result$data;
  }

  CopyWith$Variables$Mutation$GroupScenesUpdate<
    Variables$Mutation$GroupScenesUpdate
  >
  get copyWith => CopyWith$Variables$Mutation$GroupScenesUpdate(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$GroupScenesUpdate ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$input = input;
    final lOther$input = other.input;
    if (l$input.length != lOther$input.length) {
      return false;
    }
    for (int i = 0; i < l$input.length; i++) {
      final l$input$entry = l$input[i];
      final lOther$input$entry = lOther$input[i];
      if (l$input$entry != lOther$input$entry) {
        return false;
      }
    }
    return true;
  }

  @override
  int get hashCode {
    final l$input = input;
    return Object.hashAll([Object.hashAll(l$input.map((v) => v))]);
  }
}

abstract class CopyWith$Variables$Mutation$GroupScenesUpdate<TRes> {
  factory CopyWith$Variables$Mutation$GroupScenesUpdate(
    Variables$Mutation$GroupScenesUpdate instance,
    TRes Function(Variables$Mutation$GroupScenesUpdate) then,
  ) = _CopyWithImpl$Variables$Mutation$GroupScenesUpdate;

  factory CopyWith$Variables$Mutation$GroupScenesUpdate.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$GroupScenesUpdate;

  TRes call({List<Input$SceneUpdateInput>? input});
}

class _CopyWithImpl$Variables$Mutation$GroupScenesUpdate<TRes>
    implements CopyWith$Variables$Mutation$GroupScenesUpdate<TRes> {
  _CopyWithImpl$Variables$Mutation$GroupScenesUpdate(
    this._instance,
    this._then,
  );

  final Variables$Mutation$GroupScenesUpdate _instance;

  final TRes Function(Variables$Mutation$GroupScenesUpdate) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$GroupScenesUpdate._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as List<Input$SceneUpdateInput>),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$GroupScenesUpdate<TRes>
    implements CopyWith$Variables$Mutation$GroupScenesUpdate<TRes> {
  _CopyWithStubImpl$Variables$Mutation$GroupScenesUpdate(this._res);

  TRes _res;

  call({List<Input$SceneUpdateInput>? input}) => _res;
}

class Mutation$GroupScenesUpdate {
  Mutation$GroupScenesUpdate({
    this.scenesUpdate,
    this.$__typename = 'Mutation',
  });

  factory Mutation$GroupScenesUpdate.fromJson(Map<String, dynamic> json) {
    final l$scenesUpdate = json['scenesUpdate'];
    final l$$__typename = json['__typename'];
    return Mutation$GroupScenesUpdate(
      scenesUpdate: (l$scenesUpdate as List<dynamic>?)
          ?.map(
            (e) => e == null
                ? null
                : Mutation$GroupScenesUpdate$scenesUpdate.fromJson(
                    (e as Map<String, dynamic>),
                  ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Mutation$GroupScenesUpdate$scenesUpdate?>? scenesUpdate;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$scenesUpdate = scenesUpdate;
    _resultData['scenesUpdate'] = l$scenesUpdate
        ?.map((e) => e?.toJson())
        .toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$scenesUpdate = scenesUpdate;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$scenesUpdate == null
          ? null
          : Object.hashAll(l$scenesUpdate.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$GroupScenesUpdate ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$scenesUpdate = scenesUpdate;
    final lOther$scenesUpdate = other.scenesUpdate;
    if (l$scenesUpdate != null && lOther$scenesUpdate != null) {
      if (l$scenesUpdate.length != lOther$scenesUpdate.length) {
        return false;
      }
      for (int i = 0; i < l$scenesUpdate.length; i++) {
        final l$scenesUpdate$entry = l$scenesUpdate[i];
        final lOther$scenesUpdate$entry = lOther$scenesUpdate[i];
        if (l$scenesUpdate$entry != lOther$scenesUpdate$entry) {
          return false;
        }
      }
    } else if (l$scenesUpdate != lOther$scenesUpdate) {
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

extension UtilityExtension$Mutation$GroupScenesUpdate
    on Mutation$GroupScenesUpdate {
  CopyWith$Mutation$GroupScenesUpdate<Mutation$GroupScenesUpdate>
  get copyWith => CopyWith$Mutation$GroupScenesUpdate(this, (i) => i);
}

abstract class CopyWith$Mutation$GroupScenesUpdate<TRes> {
  factory CopyWith$Mutation$GroupScenesUpdate(
    Mutation$GroupScenesUpdate instance,
    TRes Function(Mutation$GroupScenesUpdate) then,
  ) = _CopyWithImpl$Mutation$GroupScenesUpdate;

  factory CopyWith$Mutation$GroupScenesUpdate.stub(TRes res) =
      _CopyWithStubImpl$Mutation$GroupScenesUpdate;

  TRes call({
    List<Mutation$GroupScenesUpdate$scenesUpdate?>? scenesUpdate,
    String? $__typename,
  });
  TRes scenesUpdate(
    Iterable<Mutation$GroupScenesUpdate$scenesUpdate?>? Function(
      Iterable<
        CopyWith$Mutation$GroupScenesUpdate$scenesUpdate<
          Mutation$GroupScenesUpdate$scenesUpdate
        >?
      >?,
    )
    _fn,
  );
}

class _CopyWithImpl$Mutation$GroupScenesUpdate<TRes>
    implements CopyWith$Mutation$GroupScenesUpdate<TRes> {
  _CopyWithImpl$Mutation$GroupScenesUpdate(this._instance, this._then);

  final Mutation$GroupScenesUpdate _instance;

  final TRes Function(Mutation$GroupScenesUpdate) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? scenesUpdate = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$GroupScenesUpdate(
      scenesUpdate: scenesUpdate == _undefined
          ? _instance.scenesUpdate
          : (scenesUpdate as List<Mutation$GroupScenesUpdate$scenesUpdate?>?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes scenesUpdate(
    Iterable<Mutation$GroupScenesUpdate$scenesUpdate?>? Function(
      Iterable<
        CopyWith$Mutation$GroupScenesUpdate$scenesUpdate<
          Mutation$GroupScenesUpdate$scenesUpdate
        >?
      >?,
    )
    _fn,
  ) => call(
    scenesUpdate: _fn(
      _instance.scenesUpdate?.map(
        (e) => e == null
            ? null
            : CopyWith$Mutation$GroupScenesUpdate$scenesUpdate(e, (i) => i),
      ),
    )?.toList(),
  );
}

class _CopyWithStubImpl$Mutation$GroupScenesUpdate<TRes>
    implements CopyWith$Mutation$GroupScenesUpdate<TRes> {
  _CopyWithStubImpl$Mutation$GroupScenesUpdate(this._res);

  TRes _res;

  call({
    List<Mutation$GroupScenesUpdate$scenesUpdate?>? scenesUpdate,
    String? $__typename,
  }) => _res;

  scenesUpdate(_fn) => _res;
}

const documentNodeMutationGroupScenesUpdate = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'GroupScenesUpdate'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: ListTypeNode(
            type: NamedTypeNode(
              name: NameNode(value: 'SceneUpdateInput'),
              isNonNull: true,
            ),
            isNonNull: true,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'scenesUpdate'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'input'),
                value: VariableNode(name: NameNode(value: 'input')),
              ),
            ],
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
  ],
);
Mutation$GroupScenesUpdate _parserFn$Mutation$GroupScenesUpdate(
  Map<String, dynamic> data,
) => Mutation$GroupScenesUpdate.fromJson(data);
typedef OnMutationCompleted$Mutation$GroupScenesUpdate =
    FutureOr<void> Function(Map<String, dynamic>?, Mutation$GroupScenesUpdate?);

class Options$Mutation$GroupScenesUpdate
    extends graphql.MutationOptions<Mutation$GroupScenesUpdate> {
  Options$Mutation$GroupScenesUpdate({
    String? operationName,
    required Variables$Mutation$GroupScenesUpdate variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$GroupScenesUpdate? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$GroupScenesUpdate? onCompleted,
    graphql.OnMutationUpdate<Mutation$GroupScenesUpdate>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$GroupScenesUpdate(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationGroupScenesUpdate,
         parserFn: _parserFn$Mutation$GroupScenesUpdate,
       );

  final OnMutationCompleted$Mutation$GroupScenesUpdate? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$GroupScenesUpdate
    extends graphql.WatchQueryOptions<Mutation$GroupScenesUpdate> {
  WatchOptions$Mutation$GroupScenesUpdate({
    String? operationName,
    required Variables$Mutation$GroupScenesUpdate variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$GroupScenesUpdate? typedOptimisticResult,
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
         document: documentNodeMutationGroupScenesUpdate,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$GroupScenesUpdate,
       );
}

extension ClientExtension$Mutation$GroupScenesUpdate on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$GroupScenesUpdate>>
  mutate$GroupScenesUpdate(Options$Mutation$GroupScenesUpdate options) async =>
      await this.mutate(options);

  graphql.ObservableQuery<Mutation$GroupScenesUpdate>
  watchMutation$GroupScenesUpdate(
    WatchOptions$Mutation$GroupScenesUpdate options,
  ) => this.watchMutation(options);
}

class Mutation$GroupScenesUpdate$HookResult {
  Mutation$GroupScenesUpdate$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$GroupScenesUpdate runMutation;

  final graphql.QueryResult<Mutation$GroupScenesUpdate> result;
}

Mutation$GroupScenesUpdate$HookResult useMutation$GroupScenesUpdate([
  WidgetOptions$Mutation$GroupScenesUpdate? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$GroupScenesUpdate(),
  );
  return Mutation$GroupScenesUpdate$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$GroupScenesUpdate>
useWatchMutation$GroupScenesUpdate(
  WatchOptions$Mutation$GroupScenesUpdate options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$GroupScenesUpdate
    extends graphql.MutationOptions<Mutation$GroupScenesUpdate> {
  WidgetOptions$Mutation$GroupScenesUpdate({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$GroupScenesUpdate? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$GroupScenesUpdate? onCompleted,
    graphql.OnMutationUpdate<Mutation$GroupScenesUpdate>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$GroupScenesUpdate(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationGroupScenesUpdate,
         parserFn: _parserFn$Mutation$GroupScenesUpdate,
       );

  final OnMutationCompleted$Mutation$GroupScenesUpdate? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$GroupScenesUpdate =
    graphql.MultiSourceResult<Mutation$GroupScenesUpdate> Function(
      Variables$Mutation$GroupScenesUpdate, {
      Object? optimisticResult,
      Mutation$GroupScenesUpdate? typedOptimisticResult,
    });
typedef Builder$Mutation$GroupScenesUpdate = widgets.Widget Function(
  RunMutation$Mutation$GroupScenesUpdate,
  graphql.QueryResult<Mutation$GroupScenesUpdate>?,
);

class Mutation$GroupScenesUpdate$Widget
    extends graphql_flutter.Mutation<Mutation$GroupScenesUpdate> {
  Mutation$GroupScenesUpdate$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$GroupScenesUpdate? options,
    required Builder$Mutation$GroupScenesUpdate builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$GroupScenesUpdate(),
         builder: (run, result) => builder(
           (variables, {optimisticResult, typedOptimisticResult}) => run(
             variables.toJson(),
             optimisticResult:
                 optimisticResult ?? typedOptimisticResult?.toJson(),
           ),
           result,
         ),
       );
}

class Mutation$GroupScenesUpdate$scenesUpdate {
  Mutation$GroupScenesUpdate$scenesUpdate({
    required this.id,
    this.$__typename = 'Scene',
  });

  factory Mutation$GroupScenesUpdate$scenesUpdate.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Mutation$GroupScenesUpdate$scenesUpdate(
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
    if (other is! Mutation$GroupScenesUpdate$scenesUpdate ||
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

extension UtilityExtension$Mutation$GroupScenesUpdate$scenesUpdate
    on Mutation$GroupScenesUpdate$scenesUpdate {
  CopyWith$Mutation$GroupScenesUpdate$scenesUpdate<
    Mutation$GroupScenesUpdate$scenesUpdate
  >
  get copyWith =>
      CopyWith$Mutation$GroupScenesUpdate$scenesUpdate(this, (i) => i);
}

abstract class CopyWith$Mutation$GroupScenesUpdate$scenesUpdate<TRes> {
  factory CopyWith$Mutation$GroupScenesUpdate$scenesUpdate(
    Mutation$GroupScenesUpdate$scenesUpdate instance,
    TRes Function(Mutation$GroupScenesUpdate$scenesUpdate) then,
  ) = _CopyWithImpl$Mutation$GroupScenesUpdate$scenesUpdate;

  factory CopyWith$Mutation$GroupScenesUpdate$scenesUpdate.stub(TRes res) =
      _CopyWithStubImpl$Mutation$GroupScenesUpdate$scenesUpdate;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Mutation$GroupScenesUpdate$scenesUpdate<TRes>
    implements CopyWith$Mutation$GroupScenesUpdate$scenesUpdate<TRes> {
  _CopyWithImpl$Mutation$GroupScenesUpdate$scenesUpdate(
    this._instance,
    this._then,
  );

  final Mutation$GroupScenesUpdate$scenesUpdate _instance;

  final TRes Function(Mutation$GroupScenesUpdate$scenesUpdate) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Mutation$GroupScenesUpdate$scenesUpdate(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Mutation$GroupScenesUpdate$scenesUpdate<TRes>
    implements CopyWith$Mutation$GroupScenesUpdate$scenesUpdate<TRes> {
  _CopyWithStubImpl$Mutation$GroupScenesUpdate$scenesUpdate(this._res);

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}

class Variables$Mutation$GroupReorderSubGroups {
  factory Variables$Mutation$GroupReorderSubGroups({
    required Input$ReorderSubGroupsInput input,
  }) => Variables$Mutation$GroupReorderSubGroups._({r'input': input});

  Variables$Mutation$GroupReorderSubGroups._(this._$data);

  factory Variables$Mutation$GroupReorderSubGroups.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$ReorderSubGroupsInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$GroupReorderSubGroups._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$ReorderSubGroupsInput get input =>
      (_$data['input'] as Input$ReorderSubGroupsInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$GroupReorderSubGroups<
    Variables$Mutation$GroupReorderSubGroups
  >
  get copyWith =>
      CopyWith$Variables$Mutation$GroupReorderSubGroups(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$GroupReorderSubGroups ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$input = input;
    final lOther$input = other.input;
    if (l$input != lOther$input) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$input = input;
    return Object.hashAll([l$input]);
  }
}

abstract class CopyWith$Variables$Mutation$GroupReorderSubGroups<TRes> {
  factory CopyWith$Variables$Mutation$GroupReorderSubGroups(
    Variables$Mutation$GroupReorderSubGroups instance,
    TRes Function(Variables$Mutation$GroupReorderSubGroups) then,
  ) = _CopyWithImpl$Variables$Mutation$GroupReorderSubGroups;

  factory CopyWith$Variables$Mutation$GroupReorderSubGroups.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$GroupReorderSubGroups;

  TRes call({Input$ReorderSubGroupsInput? input});
}

class _CopyWithImpl$Variables$Mutation$GroupReorderSubGroups<TRes>
    implements CopyWith$Variables$Mutation$GroupReorderSubGroups<TRes> {
  _CopyWithImpl$Variables$Mutation$GroupReorderSubGroups(
    this._instance,
    this._then,
  );

  final Variables$Mutation$GroupReorderSubGroups _instance;

  final TRes Function(Variables$Mutation$GroupReorderSubGroups) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$GroupReorderSubGroups._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$ReorderSubGroupsInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$GroupReorderSubGroups<TRes>
    implements CopyWith$Variables$Mutation$GroupReorderSubGroups<TRes> {
  _CopyWithStubImpl$Variables$Mutation$GroupReorderSubGroups(this._res);

  TRes _res;

  call({Input$ReorderSubGroupsInput? input}) => _res;
}

class Mutation$GroupReorderSubGroups {
  Mutation$GroupReorderSubGroups({
    required this.reorderSubGroups,
    this.$__typename = 'Mutation',
  });

  factory Mutation$GroupReorderSubGroups.fromJson(Map<String, dynamic> json) {
    final l$reorderSubGroups = json['reorderSubGroups'];
    final l$$__typename = json['__typename'];
    return Mutation$GroupReorderSubGroups(
      reorderSubGroups: (l$reorderSubGroups as bool),
      $__typename: (l$$__typename as String),
    );
  }

  final bool reorderSubGroups;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$reorderSubGroups = reorderSubGroups;
    _resultData['reorderSubGroups'] = l$reorderSubGroups;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$reorderSubGroups = reorderSubGroups;
    final l$$__typename = $__typename;
    return Object.hashAll([l$reorderSubGroups, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$GroupReorderSubGroups ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$reorderSubGroups = reorderSubGroups;
    final lOther$reorderSubGroups = other.reorderSubGroups;
    if (l$reorderSubGroups != lOther$reorderSubGroups) {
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

extension UtilityExtension$Mutation$GroupReorderSubGroups
    on Mutation$GroupReorderSubGroups {
  CopyWith$Mutation$GroupReorderSubGroups<Mutation$GroupReorderSubGroups>
  get copyWith => CopyWith$Mutation$GroupReorderSubGroups(this, (i) => i);
}

abstract class CopyWith$Mutation$GroupReorderSubGroups<TRes> {
  factory CopyWith$Mutation$GroupReorderSubGroups(
    Mutation$GroupReorderSubGroups instance,
    TRes Function(Mutation$GroupReorderSubGroups) then,
  ) = _CopyWithImpl$Mutation$GroupReorderSubGroups;

  factory CopyWith$Mutation$GroupReorderSubGroups.stub(TRes res) =
      _CopyWithStubImpl$Mutation$GroupReorderSubGroups;

  TRes call({bool? reorderSubGroups, String? $__typename});
}

class _CopyWithImpl$Mutation$GroupReorderSubGroups<TRes>
    implements CopyWith$Mutation$GroupReorderSubGroups<TRes> {
  _CopyWithImpl$Mutation$GroupReorderSubGroups(this._instance, this._then);

  final Mutation$GroupReorderSubGroups _instance;

  final TRes Function(Mutation$GroupReorderSubGroups) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? reorderSubGroups = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$GroupReorderSubGroups(
      reorderSubGroups:
          reorderSubGroups == _undefined || reorderSubGroups == null
          ? _instance.reorderSubGroups
          : (reorderSubGroups as bool),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Mutation$GroupReorderSubGroups<TRes>
    implements CopyWith$Mutation$GroupReorderSubGroups<TRes> {
  _CopyWithStubImpl$Mutation$GroupReorderSubGroups(this._res);

  TRes _res;

  call({bool? reorderSubGroups, String? $__typename}) => _res;
}

const documentNodeMutationGroupReorderSubGroups = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'GroupReorderSubGroups'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'ReorderSubGroupsInput'),
            isNonNull: true,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'reorderSubGroups'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'input'),
                value: VariableNode(name: NameNode(value: 'input')),
              ),
            ],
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
  ],
);
Mutation$GroupReorderSubGroups _parserFn$Mutation$GroupReorderSubGroups(
  Map<String, dynamic> data,
) => Mutation$GroupReorderSubGroups.fromJson(data);
typedef OnMutationCompleted$Mutation$GroupReorderSubGroups =
    FutureOr<void> Function(
      Map<String, dynamic>?,
      Mutation$GroupReorderSubGroups?,
    );

class Options$Mutation$GroupReorderSubGroups
    extends graphql.MutationOptions<Mutation$GroupReorderSubGroups> {
  Options$Mutation$GroupReorderSubGroups({
    String? operationName,
    required Variables$Mutation$GroupReorderSubGroups variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$GroupReorderSubGroups? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$GroupReorderSubGroups? onCompleted,
    graphql.OnMutationUpdate<Mutation$GroupReorderSubGroups>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$GroupReorderSubGroups(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationGroupReorderSubGroups,
         parserFn: _parserFn$Mutation$GroupReorderSubGroups,
       );

  final OnMutationCompleted$Mutation$GroupReorderSubGroups?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$GroupReorderSubGroups
    extends graphql.WatchQueryOptions<Mutation$GroupReorderSubGroups> {
  WatchOptions$Mutation$GroupReorderSubGroups({
    String? operationName,
    required Variables$Mutation$GroupReorderSubGroups variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$GroupReorderSubGroups? typedOptimisticResult,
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
         document: documentNodeMutationGroupReorderSubGroups,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$GroupReorderSubGroups,
       );
}

extension ClientExtension$Mutation$GroupReorderSubGroups
    on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$GroupReorderSubGroups>>
  mutate$GroupReorderSubGroups(
    Options$Mutation$GroupReorderSubGroups options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$GroupReorderSubGroups>
  watchMutation$GroupReorderSubGroups(
    WatchOptions$Mutation$GroupReorderSubGroups options,
  ) => this.watchMutation(options);
}

class Mutation$GroupReorderSubGroups$HookResult {
  Mutation$GroupReorderSubGroups$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$GroupReorderSubGroups runMutation;

  final graphql.QueryResult<Mutation$GroupReorderSubGroups> result;
}

Mutation$GroupReorderSubGroups$HookResult useMutation$GroupReorderSubGroups([
  WidgetOptions$Mutation$GroupReorderSubGroups? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$GroupReorderSubGroups(),
  );
  return Mutation$GroupReorderSubGroups$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$GroupReorderSubGroups>
useWatchMutation$GroupReorderSubGroups(
  WatchOptions$Mutation$GroupReorderSubGroups options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$GroupReorderSubGroups
    extends graphql.MutationOptions<Mutation$GroupReorderSubGroups> {
  WidgetOptions$Mutation$GroupReorderSubGroups({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$GroupReorderSubGroups? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$GroupReorderSubGroups? onCompleted,
    graphql.OnMutationUpdate<Mutation$GroupReorderSubGroups>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$GroupReorderSubGroups(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationGroupReorderSubGroups,
         parserFn: _parserFn$Mutation$GroupReorderSubGroups,
       );

  final OnMutationCompleted$Mutation$GroupReorderSubGroups?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$GroupReorderSubGroups =
    graphql.MultiSourceResult<Mutation$GroupReorderSubGroups> Function(
      Variables$Mutation$GroupReorderSubGroups, {
      Object? optimisticResult,
      Mutation$GroupReorderSubGroups? typedOptimisticResult,
    });
typedef Builder$Mutation$GroupReorderSubGroups = widgets.Widget Function(
  RunMutation$Mutation$GroupReorderSubGroups,
  graphql.QueryResult<Mutation$GroupReorderSubGroups>?,
);

class Mutation$GroupReorderSubGroups$Widget
    extends graphql_flutter.Mutation<Mutation$GroupReorderSubGroups> {
  Mutation$GroupReorderSubGroups$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$GroupReorderSubGroups? options,
    required Builder$Mutation$GroupReorderSubGroups builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$GroupReorderSubGroups(),
         builder: (run, result) => builder(
           (variables, {optimisticResult, typedOptimisticResult}) => run(
             variables.toJson(),
             optimisticResult:
                 optimisticResult ?? typedOptimisticResult?.toJson(),
           ),
           result,
         ),
       );
}
