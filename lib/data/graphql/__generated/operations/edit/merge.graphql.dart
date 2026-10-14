import '../../schema/types/performer.graphql.dart';
import '../../schema/types/scene.graphql.dart';
import '../../schema/types/tag.graphql.dart';

import 'dart:async';

import 'package:flutter/widgets.dart' as widgets;
import 'package:gql/ast.dart';
import 'package:graphql/client.dart' as graphql;
import 'package:graphql_flutter/graphql_flutter.dart' as graphql_flutter;

class Variables$Mutation$MergeTags {
  factory Variables$Mutation$MergeTags({required Input$TagsMergeInput input}) =>
      Variables$Mutation$MergeTags._({r'input': input});

  Variables$Mutation$MergeTags._(this._$data);

  factory Variables$Mutation$MergeTags.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$TagsMergeInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$MergeTags._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$TagsMergeInput get input => (_$data['input'] as Input$TagsMergeInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$MergeTags<Variables$Mutation$MergeTags>
  get copyWith => CopyWith$Variables$Mutation$MergeTags(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$MergeTags ||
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

abstract class CopyWith$Variables$Mutation$MergeTags<TRes> {
  factory CopyWith$Variables$Mutation$MergeTags(
    Variables$Mutation$MergeTags instance,
    TRes Function(Variables$Mutation$MergeTags) then,
  ) = _CopyWithImpl$Variables$Mutation$MergeTags;

  factory CopyWith$Variables$Mutation$MergeTags.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$MergeTags;

  TRes call({Input$TagsMergeInput? input});
}

class _CopyWithImpl$Variables$Mutation$MergeTags<TRes>
    implements CopyWith$Variables$Mutation$MergeTags<TRes> {
  _CopyWithImpl$Variables$Mutation$MergeTags(this._instance, this._then);

  final Variables$Mutation$MergeTags _instance;

  final TRes Function(Variables$Mutation$MergeTags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$MergeTags._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$TagsMergeInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$MergeTags<TRes>
    implements CopyWith$Variables$Mutation$MergeTags<TRes> {
  _CopyWithStubImpl$Variables$Mutation$MergeTags(this._res);

  TRes _res;

  call({Input$TagsMergeInput? input}) => _res;
}

class Mutation$MergeTags {
  Mutation$MergeTags({this.tagsMerge, this.$__typename = 'Mutation'});

  factory Mutation$MergeTags.fromJson(Map<String, dynamic> json) {
    final l$tagsMerge = json['tagsMerge'];
    final l$$__typename = json['__typename'];
    return Mutation$MergeTags(
      tagsMerge: l$tagsMerge == null
          ? null
          : Mutation$MergeTags$tagsMerge.fromJson(
              (l$tagsMerge as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Mutation$MergeTags$tagsMerge? tagsMerge;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$tagsMerge = tagsMerge;
    _resultData['tagsMerge'] = l$tagsMerge?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$tagsMerge = tagsMerge;
    final l$$__typename = $__typename;
    return Object.hashAll([l$tagsMerge, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$MergeTags || runtimeType != other.runtimeType) {
      return false;
    }
    final l$tagsMerge = tagsMerge;
    final lOther$tagsMerge = other.tagsMerge;
    if (l$tagsMerge != lOther$tagsMerge) {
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

extension UtilityExtension$Mutation$MergeTags on Mutation$MergeTags {
  CopyWith$Mutation$MergeTags<Mutation$MergeTags> get copyWith =>
      CopyWith$Mutation$MergeTags(this, (i) => i);
}

abstract class CopyWith$Mutation$MergeTags<TRes> {
  factory CopyWith$Mutation$MergeTags(
    Mutation$MergeTags instance,
    TRes Function(Mutation$MergeTags) then,
  ) = _CopyWithImpl$Mutation$MergeTags;

  factory CopyWith$Mutation$MergeTags.stub(TRes res) =
      _CopyWithStubImpl$Mutation$MergeTags;

  TRes call({Mutation$MergeTags$tagsMerge? tagsMerge, String? $__typename});
  CopyWith$Mutation$MergeTags$tagsMerge<TRes> get tagsMerge;
}

class _CopyWithImpl$Mutation$MergeTags<TRes>
    implements CopyWith$Mutation$MergeTags<TRes> {
  _CopyWithImpl$Mutation$MergeTags(this._instance, this._then);

  final Mutation$MergeTags _instance;

  final TRes Function(Mutation$MergeTags) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? tagsMerge = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$MergeTags(
      tagsMerge: tagsMerge == _undefined
          ? _instance.tagsMerge
          : (tagsMerge as Mutation$MergeTags$tagsMerge?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Mutation$MergeTags$tagsMerge<TRes> get tagsMerge {
    final local$tagsMerge = _instance.tagsMerge;
    return local$tagsMerge == null
        ? CopyWith$Mutation$MergeTags$tagsMerge.stub(_then(_instance))
        : CopyWith$Mutation$MergeTags$tagsMerge(
            local$tagsMerge,
            (e) => call(tagsMerge: e),
          );
  }
}

class _CopyWithStubImpl$Mutation$MergeTags<TRes>
    implements CopyWith$Mutation$MergeTags<TRes> {
  _CopyWithStubImpl$Mutation$MergeTags(this._res);

  TRes _res;

  call({Mutation$MergeTags$tagsMerge? tagsMerge, String? $__typename}) => _res;

  CopyWith$Mutation$MergeTags$tagsMerge<TRes> get tagsMerge =>
      CopyWith$Mutation$MergeTags$tagsMerge.stub(_res);
}

const documentNodeMutationMergeTags = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'MergeTags'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'TagsMergeInput'),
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
            name: NameNode(value: 'tagsMerge'),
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
Mutation$MergeTags _parserFn$Mutation$MergeTags(Map<String, dynamic> data) =>
    Mutation$MergeTags.fromJson(data);
typedef OnMutationCompleted$Mutation$MergeTags = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$MergeTags?,
);

class Options$Mutation$MergeTags
    extends graphql.MutationOptions<Mutation$MergeTags> {
  Options$Mutation$MergeTags({
    String? operationName,
    required Variables$Mutation$MergeTags variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$MergeTags? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$MergeTags? onCompleted,
    graphql.OnMutationUpdate<Mutation$MergeTags>? update,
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
                 data == null ? null : _parserFn$Mutation$MergeTags(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationMergeTags,
         parserFn: _parserFn$Mutation$MergeTags,
       );

  final OnMutationCompleted$Mutation$MergeTags? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$MergeTags
    extends graphql.WatchQueryOptions<Mutation$MergeTags> {
  WatchOptions$Mutation$MergeTags({
    String? operationName,
    required Variables$Mutation$MergeTags variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$MergeTags? typedOptimisticResult,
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
         document: documentNodeMutationMergeTags,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$MergeTags,
       );
}

extension ClientExtension$Mutation$MergeTags on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$MergeTags>> mutate$MergeTags(
    Options$Mutation$MergeTags options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$MergeTags> watchMutation$MergeTags(
    WatchOptions$Mutation$MergeTags options,
  ) => this.watchMutation(options);
}

class Mutation$MergeTags$HookResult {
  Mutation$MergeTags$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$MergeTags runMutation;

  final graphql.QueryResult<Mutation$MergeTags> result;
}

Mutation$MergeTags$HookResult useMutation$MergeTags([
  WidgetOptions$Mutation$MergeTags? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$MergeTags(),
  );
  return Mutation$MergeTags$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$MergeTags> useWatchMutation$MergeTags(
  WatchOptions$Mutation$MergeTags options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$MergeTags
    extends graphql.MutationOptions<Mutation$MergeTags> {
  WidgetOptions$Mutation$MergeTags({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$MergeTags? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$MergeTags? onCompleted,
    graphql.OnMutationUpdate<Mutation$MergeTags>? update,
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
                 data == null ? null : _parserFn$Mutation$MergeTags(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationMergeTags,
         parserFn: _parserFn$Mutation$MergeTags,
       );

  final OnMutationCompleted$Mutation$MergeTags? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$MergeTags =
    graphql.MultiSourceResult<Mutation$MergeTags> Function(
      Variables$Mutation$MergeTags, {
      Object? optimisticResult,
      Mutation$MergeTags? typedOptimisticResult,
    });
typedef Builder$Mutation$MergeTags = widgets.Widget Function(
  RunMutation$Mutation$MergeTags,
  graphql.QueryResult<Mutation$MergeTags>?,
);

class Mutation$MergeTags$Widget
    extends graphql_flutter.Mutation<Mutation$MergeTags> {
  Mutation$MergeTags$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$MergeTags? options,
    required Builder$Mutation$MergeTags builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$MergeTags(),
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

class Mutation$MergeTags$tagsMerge {
  Mutation$MergeTags$tagsMerge({required this.id, this.$__typename = 'Tag'});

  factory Mutation$MergeTags$tagsMerge.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Mutation$MergeTags$tagsMerge(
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
    if (other is! Mutation$MergeTags$tagsMerge ||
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

extension UtilityExtension$Mutation$MergeTags$tagsMerge
    on Mutation$MergeTags$tagsMerge {
  CopyWith$Mutation$MergeTags$tagsMerge<Mutation$MergeTags$tagsMerge>
  get copyWith => CopyWith$Mutation$MergeTags$tagsMerge(this, (i) => i);
}

abstract class CopyWith$Mutation$MergeTags$tagsMerge<TRes> {
  factory CopyWith$Mutation$MergeTags$tagsMerge(
    Mutation$MergeTags$tagsMerge instance,
    TRes Function(Mutation$MergeTags$tagsMerge) then,
  ) = _CopyWithImpl$Mutation$MergeTags$tagsMerge;

  factory CopyWith$Mutation$MergeTags$tagsMerge.stub(TRes res) =
      _CopyWithStubImpl$Mutation$MergeTags$tagsMerge;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Mutation$MergeTags$tagsMerge<TRes>
    implements CopyWith$Mutation$MergeTags$tagsMerge<TRes> {
  _CopyWithImpl$Mutation$MergeTags$tagsMerge(this._instance, this._then);

  final Mutation$MergeTags$tagsMerge _instance;

  final TRes Function(Mutation$MergeTags$tagsMerge) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Mutation$MergeTags$tagsMerge(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Mutation$MergeTags$tagsMerge<TRes>
    implements CopyWith$Mutation$MergeTags$tagsMerge<TRes> {
  _CopyWithStubImpl$Mutation$MergeTags$tagsMerge(this._res);

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}

class Variables$Mutation$MergePerformers {
  factory Variables$Mutation$MergePerformers({
    required Input$PerformerMergeInput input,
  }) => Variables$Mutation$MergePerformers._({r'input': input});

  Variables$Mutation$MergePerformers._(this._$data);

  factory Variables$Mutation$MergePerformers.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$PerformerMergeInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$MergePerformers._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$PerformerMergeInput get input =>
      (_$data['input'] as Input$PerformerMergeInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$MergePerformers<
    Variables$Mutation$MergePerformers
  >
  get copyWith => CopyWith$Variables$Mutation$MergePerformers(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$MergePerformers ||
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

abstract class CopyWith$Variables$Mutation$MergePerformers<TRes> {
  factory CopyWith$Variables$Mutation$MergePerformers(
    Variables$Mutation$MergePerformers instance,
    TRes Function(Variables$Mutation$MergePerformers) then,
  ) = _CopyWithImpl$Variables$Mutation$MergePerformers;

  factory CopyWith$Variables$Mutation$MergePerformers.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$MergePerformers;

  TRes call({Input$PerformerMergeInput? input});
}

class _CopyWithImpl$Variables$Mutation$MergePerformers<TRes>
    implements CopyWith$Variables$Mutation$MergePerformers<TRes> {
  _CopyWithImpl$Variables$Mutation$MergePerformers(this._instance, this._then);

  final Variables$Mutation$MergePerformers _instance;

  final TRes Function(Variables$Mutation$MergePerformers) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$MergePerformers._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$PerformerMergeInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$MergePerformers<TRes>
    implements CopyWith$Variables$Mutation$MergePerformers<TRes> {
  _CopyWithStubImpl$Variables$Mutation$MergePerformers(this._res);

  TRes _res;

  call({Input$PerformerMergeInput? input}) => _res;
}

class Mutation$MergePerformers {
  Mutation$MergePerformers({
    required this.performerMerge,
    this.$__typename = 'Mutation',
  });

  factory Mutation$MergePerformers.fromJson(Map<String, dynamic> json) {
    final l$performerMerge = json['performerMerge'];
    final l$$__typename = json['__typename'];
    return Mutation$MergePerformers(
      performerMerge: Mutation$MergePerformers$performerMerge.fromJson(
        (l$performerMerge as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Mutation$MergePerformers$performerMerge performerMerge;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$performerMerge = performerMerge;
    _resultData['performerMerge'] = l$performerMerge.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$performerMerge = performerMerge;
    final l$$__typename = $__typename;
    return Object.hashAll([l$performerMerge, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$MergePerformers ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$performerMerge = performerMerge;
    final lOther$performerMerge = other.performerMerge;
    if (l$performerMerge != lOther$performerMerge) {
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

extension UtilityExtension$Mutation$MergePerformers
    on Mutation$MergePerformers {
  CopyWith$Mutation$MergePerformers<Mutation$MergePerformers> get copyWith =>
      CopyWith$Mutation$MergePerformers(this, (i) => i);
}

abstract class CopyWith$Mutation$MergePerformers<TRes> {
  factory CopyWith$Mutation$MergePerformers(
    Mutation$MergePerformers instance,
    TRes Function(Mutation$MergePerformers) then,
  ) = _CopyWithImpl$Mutation$MergePerformers;

  factory CopyWith$Mutation$MergePerformers.stub(TRes res) =
      _CopyWithStubImpl$Mutation$MergePerformers;

  TRes call({
    Mutation$MergePerformers$performerMerge? performerMerge,
    String? $__typename,
  });
  CopyWith$Mutation$MergePerformers$performerMerge<TRes> get performerMerge;
}

class _CopyWithImpl$Mutation$MergePerformers<TRes>
    implements CopyWith$Mutation$MergePerformers<TRes> {
  _CopyWithImpl$Mutation$MergePerformers(this._instance, this._then);

  final Mutation$MergePerformers _instance;

  final TRes Function(Mutation$MergePerformers) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? performerMerge = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$MergePerformers(
      performerMerge: performerMerge == _undefined || performerMerge == null
          ? _instance.performerMerge
          : (performerMerge as Mutation$MergePerformers$performerMerge),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Mutation$MergePerformers$performerMerge<TRes> get performerMerge {
    final local$performerMerge = _instance.performerMerge;
    return CopyWith$Mutation$MergePerformers$performerMerge(
      local$performerMerge,
      (e) => call(performerMerge: e),
    );
  }
}

class _CopyWithStubImpl$Mutation$MergePerformers<TRes>
    implements CopyWith$Mutation$MergePerformers<TRes> {
  _CopyWithStubImpl$Mutation$MergePerformers(this._res);

  TRes _res;

  call({
    Mutation$MergePerformers$performerMerge? performerMerge,
    String? $__typename,
  }) => _res;

  CopyWith$Mutation$MergePerformers$performerMerge<TRes> get performerMerge =>
      CopyWith$Mutation$MergePerformers$performerMerge.stub(_res);
}

const documentNodeMutationMergePerformers = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'MergePerformers'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'PerformerMergeInput'),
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
            name: NameNode(value: 'performerMerge'),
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
Mutation$MergePerformers _parserFn$Mutation$MergePerformers(
  Map<String, dynamic> data,
) => Mutation$MergePerformers.fromJson(data);
typedef OnMutationCompleted$Mutation$MergePerformers = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$MergePerformers?,
);

class Options$Mutation$MergePerformers
    extends graphql.MutationOptions<Mutation$MergePerformers> {
  Options$Mutation$MergePerformers({
    String? operationName,
    required Variables$Mutation$MergePerformers variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$MergePerformers? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$MergePerformers? onCompleted,
    graphql.OnMutationUpdate<Mutation$MergePerformers>? update,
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
                 data == null ? null : _parserFn$Mutation$MergePerformers(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationMergePerformers,
         parserFn: _parserFn$Mutation$MergePerformers,
       );

  final OnMutationCompleted$Mutation$MergePerformers? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$MergePerformers
    extends graphql.WatchQueryOptions<Mutation$MergePerformers> {
  WatchOptions$Mutation$MergePerformers({
    String? operationName,
    required Variables$Mutation$MergePerformers variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$MergePerformers? typedOptimisticResult,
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
         document: documentNodeMutationMergePerformers,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$MergePerformers,
       );
}

extension ClientExtension$Mutation$MergePerformers on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$MergePerformers>> mutate$MergePerformers(
    Options$Mutation$MergePerformers options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$MergePerformers>
  watchMutation$MergePerformers(
    WatchOptions$Mutation$MergePerformers options,
  ) => this.watchMutation(options);
}

class Mutation$MergePerformers$HookResult {
  Mutation$MergePerformers$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$MergePerformers runMutation;

  final graphql.QueryResult<Mutation$MergePerformers> result;
}

Mutation$MergePerformers$HookResult useMutation$MergePerformers([
  WidgetOptions$Mutation$MergePerformers? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$MergePerformers(),
  );
  return Mutation$MergePerformers$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$MergePerformers>
useWatchMutation$MergePerformers(
  WatchOptions$Mutation$MergePerformers options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$MergePerformers
    extends graphql.MutationOptions<Mutation$MergePerformers> {
  WidgetOptions$Mutation$MergePerformers({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$MergePerformers? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$MergePerformers? onCompleted,
    graphql.OnMutationUpdate<Mutation$MergePerformers>? update,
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
                 data == null ? null : _parserFn$Mutation$MergePerformers(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationMergePerformers,
         parserFn: _parserFn$Mutation$MergePerformers,
       );

  final OnMutationCompleted$Mutation$MergePerformers? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$MergePerformers =
    graphql.MultiSourceResult<Mutation$MergePerformers> Function(
      Variables$Mutation$MergePerformers, {
      Object? optimisticResult,
      Mutation$MergePerformers? typedOptimisticResult,
    });
typedef Builder$Mutation$MergePerformers = widgets.Widget Function(
  RunMutation$Mutation$MergePerformers,
  graphql.QueryResult<Mutation$MergePerformers>?,
);

class Mutation$MergePerformers$Widget
    extends graphql_flutter.Mutation<Mutation$MergePerformers> {
  Mutation$MergePerformers$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$MergePerformers? options,
    required Builder$Mutation$MergePerformers builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$MergePerformers(),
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

class Mutation$MergePerformers$performerMerge {
  Mutation$MergePerformers$performerMerge({
    required this.id,
    this.$__typename = 'Performer',
  });

  factory Mutation$MergePerformers$performerMerge.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Mutation$MergePerformers$performerMerge(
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
    if (other is! Mutation$MergePerformers$performerMerge ||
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

extension UtilityExtension$Mutation$MergePerformers$performerMerge
    on Mutation$MergePerformers$performerMerge {
  CopyWith$Mutation$MergePerformers$performerMerge<
    Mutation$MergePerformers$performerMerge
  >
  get copyWith =>
      CopyWith$Mutation$MergePerformers$performerMerge(this, (i) => i);
}

abstract class CopyWith$Mutation$MergePerformers$performerMerge<TRes> {
  factory CopyWith$Mutation$MergePerformers$performerMerge(
    Mutation$MergePerformers$performerMerge instance,
    TRes Function(Mutation$MergePerformers$performerMerge) then,
  ) = _CopyWithImpl$Mutation$MergePerformers$performerMerge;

  factory CopyWith$Mutation$MergePerformers$performerMerge.stub(TRes res) =
      _CopyWithStubImpl$Mutation$MergePerformers$performerMerge;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Mutation$MergePerformers$performerMerge<TRes>
    implements CopyWith$Mutation$MergePerformers$performerMerge<TRes> {
  _CopyWithImpl$Mutation$MergePerformers$performerMerge(
    this._instance,
    this._then,
  );

  final Mutation$MergePerformers$performerMerge _instance;

  final TRes Function(Mutation$MergePerformers$performerMerge) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Mutation$MergePerformers$performerMerge(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Mutation$MergePerformers$performerMerge<TRes>
    implements CopyWith$Mutation$MergePerformers$performerMerge<TRes> {
  _CopyWithStubImpl$Mutation$MergePerformers$performerMerge(this._res);

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}

class Variables$Mutation$MergeScenes {
  factory Variables$Mutation$MergeScenes({
    required Input$SceneMergeInput input,
  }) => Variables$Mutation$MergeScenes._({r'input': input});

  Variables$Mutation$MergeScenes._(this._$data);

  factory Variables$Mutation$MergeScenes.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$SceneMergeInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$MergeScenes._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$SceneMergeInput get input => (_$data['input'] as Input$SceneMergeInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$MergeScenes<Variables$Mutation$MergeScenes>
  get copyWith => CopyWith$Variables$Mutation$MergeScenes(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$MergeScenes ||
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

abstract class CopyWith$Variables$Mutation$MergeScenes<TRes> {
  factory CopyWith$Variables$Mutation$MergeScenes(
    Variables$Mutation$MergeScenes instance,
    TRes Function(Variables$Mutation$MergeScenes) then,
  ) = _CopyWithImpl$Variables$Mutation$MergeScenes;

  factory CopyWith$Variables$Mutation$MergeScenes.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$MergeScenes;

  TRes call({Input$SceneMergeInput? input});
}

class _CopyWithImpl$Variables$Mutation$MergeScenes<TRes>
    implements CopyWith$Variables$Mutation$MergeScenes<TRes> {
  _CopyWithImpl$Variables$Mutation$MergeScenes(this._instance, this._then);

  final Variables$Mutation$MergeScenes _instance;

  final TRes Function(Variables$Mutation$MergeScenes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$MergeScenes._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$SceneMergeInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$MergeScenes<TRes>
    implements CopyWith$Variables$Mutation$MergeScenes<TRes> {
  _CopyWithStubImpl$Variables$Mutation$MergeScenes(this._res);

  TRes _res;

  call({Input$SceneMergeInput? input}) => _res;
}

class Mutation$MergeScenes {
  Mutation$MergeScenes({this.sceneMerge, this.$__typename = 'Mutation'});

  factory Mutation$MergeScenes.fromJson(Map<String, dynamic> json) {
    final l$sceneMerge = json['sceneMerge'];
    final l$$__typename = json['__typename'];
    return Mutation$MergeScenes(
      sceneMerge: l$sceneMerge == null
          ? null
          : Mutation$MergeScenes$sceneMerge.fromJson(
              (l$sceneMerge as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Mutation$MergeScenes$sceneMerge? sceneMerge;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$sceneMerge = sceneMerge;
    _resultData['sceneMerge'] = l$sceneMerge?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$sceneMerge = sceneMerge;
    final l$$__typename = $__typename;
    return Object.hashAll([l$sceneMerge, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$MergeScenes || runtimeType != other.runtimeType) {
      return false;
    }
    final l$sceneMerge = sceneMerge;
    final lOther$sceneMerge = other.sceneMerge;
    if (l$sceneMerge != lOther$sceneMerge) {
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

extension UtilityExtension$Mutation$MergeScenes on Mutation$MergeScenes {
  CopyWith$Mutation$MergeScenes<Mutation$MergeScenes> get copyWith =>
      CopyWith$Mutation$MergeScenes(this, (i) => i);
}

abstract class CopyWith$Mutation$MergeScenes<TRes> {
  factory CopyWith$Mutation$MergeScenes(
    Mutation$MergeScenes instance,
    TRes Function(Mutation$MergeScenes) then,
  ) = _CopyWithImpl$Mutation$MergeScenes;

  factory CopyWith$Mutation$MergeScenes.stub(TRes res) =
      _CopyWithStubImpl$Mutation$MergeScenes;

  TRes call({Mutation$MergeScenes$sceneMerge? sceneMerge, String? $__typename});
  CopyWith$Mutation$MergeScenes$sceneMerge<TRes> get sceneMerge;
}

class _CopyWithImpl$Mutation$MergeScenes<TRes>
    implements CopyWith$Mutation$MergeScenes<TRes> {
  _CopyWithImpl$Mutation$MergeScenes(this._instance, this._then);

  final Mutation$MergeScenes _instance;

  final TRes Function(Mutation$MergeScenes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? sceneMerge = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$MergeScenes(
      sceneMerge: sceneMerge == _undefined
          ? _instance.sceneMerge
          : (sceneMerge as Mutation$MergeScenes$sceneMerge?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Mutation$MergeScenes$sceneMerge<TRes> get sceneMerge {
    final local$sceneMerge = _instance.sceneMerge;
    return local$sceneMerge == null
        ? CopyWith$Mutation$MergeScenes$sceneMerge.stub(_then(_instance))
        : CopyWith$Mutation$MergeScenes$sceneMerge(
            local$sceneMerge,
            (e) => call(sceneMerge: e),
          );
  }
}

class _CopyWithStubImpl$Mutation$MergeScenes<TRes>
    implements CopyWith$Mutation$MergeScenes<TRes> {
  _CopyWithStubImpl$Mutation$MergeScenes(this._res);

  TRes _res;

  call({Mutation$MergeScenes$sceneMerge? sceneMerge, String? $__typename}) =>
      _res;

  CopyWith$Mutation$MergeScenes$sceneMerge<TRes> get sceneMerge =>
      CopyWith$Mutation$MergeScenes$sceneMerge.stub(_res);
}

const documentNodeMutationMergeScenes = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'MergeScenes'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'SceneMergeInput'),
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
            name: NameNode(value: 'sceneMerge'),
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
Mutation$MergeScenes _parserFn$Mutation$MergeScenes(
  Map<String, dynamic> data,
) => Mutation$MergeScenes.fromJson(data);
typedef OnMutationCompleted$Mutation$MergeScenes = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$MergeScenes?,
);

class Options$Mutation$MergeScenes
    extends graphql.MutationOptions<Mutation$MergeScenes> {
  Options$Mutation$MergeScenes({
    String? operationName,
    required Variables$Mutation$MergeScenes variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$MergeScenes? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$MergeScenes? onCompleted,
    graphql.OnMutationUpdate<Mutation$MergeScenes>? update,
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
                 data == null ? null : _parserFn$Mutation$MergeScenes(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationMergeScenes,
         parserFn: _parserFn$Mutation$MergeScenes,
       );

  final OnMutationCompleted$Mutation$MergeScenes? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$MergeScenes
    extends graphql.WatchQueryOptions<Mutation$MergeScenes> {
  WatchOptions$Mutation$MergeScenes({
    String? operationName,
    required Variables$Mutation$MergeScenes variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$MergeScenes? typedOptimisticResult,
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
         document: documentNodeMutationMergeScenes,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$MergeScenes,
       );
}

extension ClientExtension$Mutation$MergeScenes on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$MergeScenes>> mutate$MergeScenes(
    Options$Mutation$MergeScenes options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$MergeScenes> watchMutation$MergeScenes(
    WatchOptions$Mutation$MergeScenes options,
  ) => this.watchMutation(options);
}

class Mutation$MergeScenes$HookResult {
  Mutation$MergeScenes$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$MergeScenes runMutation;

  final graphql.QueryResult<Mutation$MergeScenes> result;
}

Mutation$MergeScenes$HookResult useMutation$MergeScenes([
  WidgetOptions$Mutation$MergeScenes? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$MergeScenes(),
  );
  return Mutation$MergeScenes$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$MergeScenes> useWatchMutation$MergeScenes(
  WatchOptions$Mutation$MergeScenes options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$MergeScenes
    extends graphql.MutationOptions<Mutation$MergeScenes> {
  WidgetOptions$Mutation$MergeScenes({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$MergeScenes? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$MergeScenes? onCompleted,
    graphql.OnMutationUpdate<Mutation$MergeScenes>? update,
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
                 data == null ? null : _parserFn$Mutation$MergeScenes(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationMergeScenes,
         parserFn: _parserFn$Mutation$MergeScenes,
       );

  final OnMutationCompleted$Mutation$MergeScenes? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$MergeScenes =
    graphql.MultiSourceResult<Mutation$MergeScenes> Function(
      Variables$Mutation$MergeScenes, {
      Object? optimisticResult,
      Mutation$MergeScenes? typedOptimisticResult,
    });
typedef Builder$Mutation$MergeScenes = widgets.Widget Function(
  RunMutation$Mutation$MergeScenes,
  graphql.QueryResult<Mutation$MergeScenes>?,
);

class Mutation$MergeScenes$Widget
    extends graphql_flutter.Mutation<Mutation$MergeScenes> {
  Mutation$MergeScenes$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$MergeScenes? options,
    required Builder$Mutation$MergeScenes builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$MergeScenes(),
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

class Mutation$MergeScenes$sceneMerge {
  Mutation$MergeScenes$sceneMerge({
    required this.id,
    this.$__typename = 'Scene',
  });

  factory Mutation$MergeScenes$sceneMerge.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Mutation$MergeScenes$sceneMerge(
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
    if (other is! Mutation$MergeScenes$sceneMerge ||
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

extension UtilityExtension$Mutation$MergeScenes$sceneMerge
    on Mutation$MergeScenes$sceneMerge {
  CopyWith$Mutation$MergeScenes$sceneMerge<Mutation$MergeScenes$sceneMerge>
  get copyWith => CopyWith$Mutation$MergeScenes$sceneMerge(this, (i) => i);
}

abstract class CopyWith$Mutation$MergeScenes$sceneMerge<TRes> {
  factory CopyWith$Mutation$MergeScenes$sceneMerge(
    Mutation$MergeScenes$sceneMerge instance,
    TRes Function(Mutation$MergeScenes$sceneMerge) then,
  ) = _CopyWithImpl$Mutation$MergeScenes$sceneMerge;

  factory CopyWith$Mutation$MergeScenes$sceneMerge.stub(TRes res) =
      _CopyWithStubImpl$Mutation$MergeScenes$sceneMerge;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl$Mutation$MergeScenes$sceneMerge<TRes>
    implements CopyWith$Mutation$MergeScenes$sceneMerge<TRes> {
  _CopyWithImpl$Mutation$MergeScenes$sceneMerge(this._instance, this._then);

  final Mutation$MergeScenes$sceneMerge _instance;

  final TRes Function(Mutation$MergeScenes$sceneMerge) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Mutation$MergeScenes$sceneMerge(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Mutation$MergeScenes$sceneMerge<TRes>
    implements CopyWith$Mutation$MergeScenes$sceneMerge<TRes> {
  _CopyWithStubImpl$Mutation$MergeScenes$sceneMerge(this._res);

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}
