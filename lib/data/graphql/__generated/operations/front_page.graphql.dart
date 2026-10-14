import 'dart:async';

import 'package:champ/data/graphql/scalars.dart';
import 'package:flutter/widgets.dart' as widgets;
import 'package:gql/ast.dart';
import 'package:graphql/client.dart' as graphql;
import 'package:graphql_flutter/graphql_flutter.dart' as graphql_flutter;

class Query$FrontPageUi {
  Query$FrontPageUi({required this.configuration, this.$__typename = 'Query'});

  factory Query$FrontPageUi.fromJson(Map<String, dynamic> json) {
    final l$configuration = json['configuration'];
    final l$$__typename = json['__typename'];
    return Query$FrontPageUi(
      configuration: Query$FrontPageUi$configuration.fromJson(
        (l$configuration as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$FrontPageUi$configuration configuration;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$configuration = configuration;
    _resultData['configuration'] = l$configuration.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$configuration = configuration;
    final l$$__typename = $__typename;
    return Object.hashAll([l$configuration, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FrontPageUi || runtimeType != other.runtimeType) {
      return false;
    }
    final l$configuration = configuration;
    final lOther$configuration = other.configuration;
    if (l$configuration != lOther$configuration) {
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

extension UtilityExtension$Query$FrontPageUi on Query$FrontPageUi {
  CopyWith$Query$FrontPageUi<Query$FrontPageUi> get copyWith =>
      CopyWith$Query$FrontPageUi(this, (i) => i);
}

abstract class CopyWith$Query$FrontPageUi<TRes> {
  factory CopyWith$Query$FrontPageUi(
    Query$FrontPageUi instance,
    TRes Function(Query$FrontPageUi) then,
  ) = _CopyWithImpl$Query$FrontPageUi;

  factory CopyWith$Query$FrontPageUi.stub(TRes res) =
      _CopyWithStubImpl$Query$FrontPageUi;

  TRes call({
    Query$FrontPageUi$configuration? configuration,
    String? $__typename,
  });
  CopyWith$Query$FrontPageUi$configuration<TRes> get configuration;
}

class _CopyWithImpl$Query$FrontPageUi<TRes>
    implements CopyWith$Query$FrontPageUi<TRes> {
  _CopyWithImpl$Query$FrontPageUi(this._instance, this._then);

  final Query$FrontPageUi _instance;

  final TRes Function(Query$FrontPageUi) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? configuration = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$FrontPageUi(
      configuration: configuration == _undefined || configuration == null
          ? _instance.configuration
          : (configuration as Query$FrontPageUi$configuration),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$FrontPageUi$configuration<TRes> get configuration {
    final local$configuration = _instance.configuration;
    return CopyWith$Query$FrontPageUi$configuration(
      local$configuration,
      (e) => call(configuration: e),
    );
  }
}

class _CopyWithStubImpl$Query$FrontPageUi<TRes>
    implements CopyWith$Query$FrontPageUi<TRes> {
  _CopyWithStubImpl$Query$FrontPageUi(this._res);

  TRes _res;

  call({Query$FrontPageUi$configuration? configuration, String? $__typename}) =>
      _res;

  CopyWith$Query$FrontPageUi$configuration<TRes> get configuration =>
      CopyWith$Query$FrontPageUi$configuration.stub(_res);
}

const documentNodeQueryFrontPageUi = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'FrontPageUi'),
      variableDefinitions: [],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'configuration'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'ui'),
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
Query$FrontPageUi _parserFn$Query$FrontPageUi(Map<String, dynamic> data) =>
    Query$FrontPageUi.fromJson(data);
typedef OnQueryComplete$Query$FrontPageUi = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$FrontPageUi?,
);

class Options$Query$FrontPageUi
    extends graphql.QueryOptions<Query$FrontPageUi> {
  Options$Query$FrontPageUi({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FrontPageUi? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$FrontPageUi? onComplete,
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
                 data == null ? null : _parserFn$Query$FrontPageUi(data),
               ),
         onError: onError,
         document: documentNodeQueryFrontPageUi,
         parserFn: _parserFn$Query$FrontPageUi,
       );

  final OnQueryComplete$Query$FrontPageUi? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$FrontPageUi
    extends graphql.WatchQueryOptions<Query$FrontPageUi> {
  WatchOptions$Query$FrontPageUi({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FrontPageUi? typedOptimisticResult,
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
         document: documentNodeQueryFrontPageUi,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$FrontPageUi,
       );
}

class FetchMoreOptions$Query$FrontPageUi extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$FrontPageUi({required graphql.UpdateQuery updateQuery})
    : super(updateQuery: updateQuery, document: documentNodeQueryFrontPageUi);
}

extension ClientExtension$Query$FrontPageUi on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$FrontPageUi>> query$FrontPageUi([
    Options$Query$FrontPageUi? options,
  ]) async => await this.query(options ?? Options$Query$FrontPageUi());

  graphql.ObservableQuery<Query$FrontPageUi> watchQuery$FrontPageUi([
    WatchOptions$Query$FrontPageUi? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$FrontPageUi());

  void writeQuery$FrontPageUi({
    required Query$FrontPageUi data,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryFrontPageUi),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$FrontPageUi? readQuery$FrontPageUi({bool optimistic = true}) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryFrontPageUi),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$FrontPageUi.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$FrontPageUi> useQuery$FrontPageUi([
  Options$Query$FrontPageUi? options,
]) => graphql_flutter.useQuery(options ?? Options$Query$FrontPageUi());
graphql.ObservableQuery<Query$FrontPageUi> useWatchQuery$FrontPageUi([
  WatchOptions$Query$FrontPageUi? options,
]) =>
    graphql_flutter.useWatchQuery(options ?? WatchOptions$Query$FrontPageUi());

class Query$FrontPageUi$Widget
    extends graphql_flutter.Query<Query$FrontPageUi> {
  Query$FrontPageUi$Widget({
    widgets.Key? key,
    Options$Query$FrontPageUi? options,
    required graphql_flutter.QueryBuilder<Query$FrontPageUi> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$FrontPageUi(),
         builder: builder,
       );
}

class Query$FrontPageUi$configuration {
  Query$FrontPageUi$configuration({
    required this.ui,
    this.$__typename = 'ConfigResult',
  });

  factory Query$FrontPageUi$configuration.fromJson(Map<String, dynamic> json) {
    final l$ui = json['ui'];
    final l$$__typename = json['__typename'];
    return Query$FrontPageUi$configuration(
      ui: mapFromJson(l$ui),
      $__typename: (l$$__typename as String),
    );
  }

  final Map<String, dynamic> ui;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$ui = ui;
    _resultData['ui'] = mapToJson(l$ui);
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$ui = ui;
    final l$$__typename = $__typename;
    return Object.hashAll([l$ui, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FrontPageUi$configuration ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$ui = ui;
    final lOther$ui = other.ui;
    if (l$ui != lOther$ui) {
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

extension UtilityExtension$Query$FrontPageUi$configuration
    on Query$FrontPageUi$configuration {
  CopyWith$Query$FrontPageUi$configuration<Query$FrontPageUi$configuration>
  get copyWith => CopyWith$Query$FrontPageUi$configuration(this, (i) => i);
}

abstract class CopyWith$Query$FrontPageUi$configuration<TRes> {
  factory CopyWith$Query$FrontPageUi$configuration(
    Query$FrontPageUi$configuration instance,
    TRes Function(Query$FrontPageUi$configuration) then,
  ) = _CopyWithImpl$Query$FrontPageUi$configuration;

  factory CopyWith$Query$FrontPageUi$configuration.stub(TRes res) =
      _CopyWithStubImpl$Query$FrontPageUi$configuration;

  TRes call({Map<String, dynamic>? ui, String? $__typename});
}

class _CopyWithImpl$Query$FrontPageUi$configuration<TRes>
    implements CopyWith$Query$FrontPageUi$configuration<TRes> {
  _CopyWithImpl$Query$FrontPageUi$configuration(this._instance, this._then);

  final Query$FrontPageUi$configuration _instance;

  final TRes Function(Query$FrontPageUi$configuration) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? ui = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$FrontPageUi$configuration(
          ui: ui == _undefined || ui == null
              ? _instance.ui
              : (ui as Map<String, dynamic>),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Query$FrontPageUi$configuration<TRes>
    implements CopyWith$Query$FrontPageUi$configuration<TRes> {
  _CopyWithStubImpl$Query$FrontPageUi$configuration(this._res);

  TRes _res;

  call({Map<String, dynamic>? ui, String? $__typename}) => _res;
}

class Variables$Mutation$FrontPageConfigureUi {
  factory Variables$Mutation$FrontPageConfigureUi({
    Map<String, dynamic>? input,
  }) => Variables$Mutation$FrontPageConfigureUi._({
    if (input != null) r'input': input,
  });

  Variables$Mutation$FrontPageConfigureUi._(this._$data);

  factory Variables$Mutation$FrontPageConfigureUi.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('input')) {
      final l$input = data['input'];
      result$data['input'] = l$input == null ? null : mapFromJson(l$input);
    }
    return Variables$Mutation$FrontPageConfigureUi._(result$data);
  }

  Map<String, dynamic> _$data;

  Map<String, dynamic>? get input => (_$data['input'] as Map<String, dynamic>?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('input')) {
      final l$input = input;
      result$data['input'] = l$input == null ? null : mapToJson(l$input);
    }
    return result$data;
  }

  CopyWith$Variables$Mutation$FrontPageConfigureUi<
    Variables$Mutation$FrontPageConfigureUi
  >
  get copyWith =>
      CopyWith$Variables$Mutation$FrontPageConfigureUi(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$FrontPageConfigureUi ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$input = input;
    final lOther$input = other.input;
    if (_$data.containsKey('input') != other._$data.containsKey('input')) {
      return false;
    }
    if (l$input != lOther$input) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$input = input;
    return Object.hashAll([_$data.containsKey('input') ? l$input : const {}]);
  }
}

abstract class CopyWith$Variables$Mutation$FrontPageConfigureUi<TRes> {
  factory CopyWith$Variables$Mutation$FrontPageConfigureUi(
    Variables$Mutation$FrontPageConfigureUi instance,
    TRes Function(Variables$Mutation$FrontPageConfigureUi) then,
  ) = _CopyWithImpl$Variables$Mutation$FrontPageConfigureUi;

  factory CopyWith$Variables$Mutation$FrontPageConfigureUi.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$FrontPageConfigureUi;

  TRes call({Map<String, dynamic>? input});
}

class _CopyWithImpl$Variables$Mutation$FrontPageConfigureUi<TRes>
    implements CopyWith$Variables$Mutation$FrontPageConfigureUi<TRes> {
  _CopyWithImpl$Variables$Mutation$FrontPageConfigureUi(
    this._instance,
    this._then,
  );

  final Variables$Mutation$FrontPageConfigureUi _instance;

  final TRes Function(Variables$Mutation$FrontPageConfigureUi) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$FrontPageConfigureUi._({
      ..._instance._$data,
      if (input != _undefined) 'input': (input as Map<String, dynamic>?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$FrontPageConfigureUi<TRes>
    implements CopyWith$Variables$Mutation$FrontPageConfigureUi<TRes> {
  _CopyWithStubImpl$Variables$Mutation$FrontPageConfigureUi(this._res);

  TRes _res;

  call({Map<String, dynamic>? input}) => _res;
}

class Mutation$FrontPageConfigureUi {
  Mutation$FrontPageConfigureUi({
    required this.configureUI,
    this.$__typename = 'Mutation',
  });

  factory Mutation$FrontPageConfigureUi.fromJson(Map<String, dynamic> json) {
    final l$configureUI = json['configureUI'];
    final l$$__typename = json['__typename'];
    return Mutation$FrontPageConfigureUi(
      configureUI: mapFromJson(l$configureUI),
      $__typename: (l$$__typename as String),
    );
  }

  final Map<String, dynamic> configureUI;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$configureUI = configureUI;
    _resultData['configureUI'] = mapToJson(l$configureUI);
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$configureUI = configureUI;
    final l$$__typename = $__typename;
    return Object.hashAll([l$configureUI, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$FrontPageConfigureUi ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$configureUI = configureUI;
    final lOther$configureUI = other.configureUI;
    if (l$configureUI != lOther$configureUI) {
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

extension UtilityExtension$Mutation$FrontPageConfigureUi
    on Mutation$FrontPageConfigureUi {
  CopyWith$Mutation$FrontPageConfigureUi<Mutation$FrontPageConfigureUi>
  get copyWith => CopyWith$Mutation$FrontPageConfigureUi(this, (i) => i);
}

abstract class CopyWith$Mutation$FrontPageConfigureUi<TRes> {
  factory CopyWith$Mutation$FrontPageConfigureUi(
    Mutation$FrontPageConfigureUi instance,
    TRes Function(Mutation$FrontPageConfigureUi) then,
  ) = _CopyWithImpl$Mutation$FrontPageConfigureUi;

  factory CopyWith$Mutation$FrontPageConfigureUi.stub(TRes res) =
      _CopyWithStubImpl$Mutation$FrontPageConfigureUi;

  TRes call({Map<String, dynamic>? configureUI, String? $__typename});
}

class _CopyWithImpl$Mutation$FrontPageConfigureUi<TRes>
    implements CopyWith$Mutation$FrontPageConfigureUi<TRes> {
  _CopyWithImpl$Mutation$FrontPageConfigureUi(this._instance, this._then);

  final Mutation$FrontPageConfigureUi _instance;

  final TRes Function(Mutation$FrontPageConfigureUi) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? configureUI = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$FrontPageConfigureUi(
      configureUI: configureUI == _undefined || configureUI == null
          ? _instance.configureUI
          : (configureUI as Map<String, dynamic>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Mutation$FrontPageConfigureUi<TRes>
    implements CopyWith$Mutation$FrontPageConfigureUi<TRes> {
  _CopyWithStubImpl$Mutation$FrontPageConfigureUi(this._res);

  TRes _res;

  call({Map<String, dynamic>? configureUI, String? $__typename}) => _res;
}

const documentNodeMutationFrontPageConfigureUi = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'FrontPageConfigureUi'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(name: NameNode(value: 'Map'), isNonNull: false),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'configureUI'),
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
Mutation$FrontPageConfigureUi _parserFn$Mutation$FrontPageConfigureUi(
  Map<String, dynamic> data,
) => Mutation$FrontPageConfigureUi.fromJson(data);
typedef OnMutationCompleted$Mutation$FrontPageConfigureUi =
    FutureOr<void> Function(
      Map<String, dynamic>?,
      Mutation$FrontPageConfigureUi?,
    );

class Options$Mutation$FrontPageConfigureUi
    extends graphql.MutationOptions<Mutation$FrontPageConfigureUi> {
  Options$Mutation$FrontPageConfigureUi({
    String? operationName,
    Variables$Mutation$FrontPageConfigureUi? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$FrontPageConfigureUi? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$FrontPageConfigureUi? onCompleted,
    graphql.OnMutationUpdate<Mutation$FrontPageConfigureUi>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables?.toJson() ?? {},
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
                     : _parserFn$Mutation$FrontPageConfigureUi(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationFrontPageConfigureUi,
         parserFn: _parserFn$Mutation$FrontPageConfigureUi,
       );

  final OnMutationCompleted$Mutation$FrontPageConfigureUi?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$FrontPageConfigureUi
    extends graphql.WatchQueryOptions<Mutation$FrontPageConfigureUi> {
  WatchOptions$Mutation$FrontPageConfigureUi({
    String? operationName,
    Variables$Mutation$FrontPageConfigureUi? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$FrontPageConfigureUi? typedOptimisticResult,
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
         document: documentNodeMutationFrontPageConfigureUi,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$FrontPageConfigureUi,
       );
}

extension ClientExtension$Mutation$FrontPageConfigureUi
    on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$FrontPageConfigureUi>>
  mutate$FrontPageConfigureUi([
    Options$Mutation$FrontPageConfigureUi? options,
  ]) async =>
      await this.mutate(options ?? Options$Mutation$FrontPageConfigureUi());

  graphql.ObservableQuery<Mutation$FrontPageConfigureUi>
  watchMutation$FrontPageConfigureUi([
    WatchOptions$Mutation$FrontPageConfigureUi? options,
  ]) => this.watchMutation(
    options ?? WatchOptions$Mutation$FrontPageConfigureUi(),
  );
}

class Mutation$FrontPageConfigureUi$HookResult {
  Mutation$FrontPageConfigureUi$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$FrontPageConfigureUi runMutation;

  final graphql.QueryResult<Mutation$FrontPageConfigureUi> result;
}

Mutation$FrontPageConfigureUi$HookResult useMutation$FrontPageConfigureUi([
  WidgetOptions$Mutation$FrontPageConfigureUi? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$FrontPageConfigureUi(),
  );
  return Mutation$FrontPageConfigureUi$HookResult(
    ({variables, optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables?.toJson() ?? const {},
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$FrontPageConfigureUi>
useWatchMutation$FrontPageConfigureUi([
  WatchOptions$Mutation$FrontPageConfigureUi? options,
]) => graphql_flutter.useWatchMutation(
  options ?? WatchOptions$Mutation$FrontPageConfigureUi(),
);

class WidgetOptions$Mutation$FrontPageConfigureUi
    extends graphql.MutationOptions<Mutation$FrontPageConfigureUi> {
  WidgetOptions$Mutation$FrontPageConfigureUi({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$FrontPageConfigureUi? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$FrontPageConfigureUi? onCompleted,
    graphql.OnMutationUpdate<Mutation$FrontPageConfigureUi>? update,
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
                     : _parserFn$Mutation$FrontPageConfigureUi(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationFrontPageConfigureUi,
         parserFn: _parserFn$Mutation$FrontPageConfigureUi,
       );

  final OnMutationCompleted$Mutation$FrontPageConfigureUi?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$FrontPageConfigureUi =
    graphql.MultiSourceResult<Mutation$FrontPageConfigureUi> Function({
      Variables$Mutation$FrontPageConfigureUi? variables,
      Object? optimisticResult,
      Mutation$FrontPageConfigureUi? typedOptimisticResult,
    });
typedef Builder$Mutation$FrontPageConfigureUi = widgets.Widget Function(
  RunMutation$Mutation$FrontPageConfigureUi,
  graphql.QueryResult<Mutation$FrontPageConfigureUi>?,
);

class Mutation$FrontPageConfigureUi$Widget
    extends graphql_flutter.Mutation<Mutation$FrontPageConfigureUi> {
  Mutation$FrontPageConfigureUi$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$FrontPageConfigureUi? options,
    required Builder$Mutation$FrontPageConfigureUi builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$FrontPageConfigureUi(),
         builder: (run, result) => builder(
           ({variables, optimisticResult, typedOptimisticResult}) => run(
             variables?.toJson() ?? const {},
             optimisticResult:
                 optimisticResult ?? typedOptimisticResult?.toJson(),
           ),
           result,
         ),
       );
}
