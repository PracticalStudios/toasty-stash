import 'dart:async';

import 'package:flutter/widgets.dart' as widgets;
import 'package:gql/ast.dart';
import 'package:graphql/client.dart' as graphql;
import 'package:graphql_flutter/graphql_flutter.dart' as graphql_flutter;

class Query$Credentials {
  Query$Credentials({required this.configuration, this.$__typename = 'Query'});

  factory Query$Credentials.fromJson(Map<String, dynamic> json) {
    final l$configuration = json['configuration'];
    final l$$__typename = json['__typename'];
    return Query$Credentials(
      configuration: Query$Credentials$configuration.fromJson(
        (l$configuration as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$Credentials$configuration configuration;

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
    if (other is! Query$Credentials || runtimeType != other.runtimeType) {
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

extension UtilityExtension$Query$Credentials on Query$Credentials {
  CopyWith$Query$Credentials<Query$Credentials> get copyWith =>
      CopyWith$Query$Credentials(this, (i) => i);
}

abstract class CopyWith$Query$Credentials<TRes> {
  factory CopyWith$Query$Credentials(
    Query$Credentials instance,
    TRes Function(Query$Credentials) then,
  ) = _CopyWithImpl$Query$Credentials;

  factory CopyWith$Query$Credentials.stub(TRes res) =
      _CopyWithStubImpl$Query$Credentials;

  TRes call({
    Query$Credentials$configuration? configuration,
    String? $__typename,
  });
  CopyWith$Query$Credentials$configuration<TRes> get configuration;
}

class _CopyWithImpl$Query$Credentials<TRes>
    implements CopyWith$Query$Credentials<TRes> {
  _CopyWithImpl$Query$Credentials(this._instance, this._then);

  final Query$Credentials _instance;

  final TRes Function(Query$Credentials) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? configuration = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$Credentials(
      configuration: configuration == _undefined || configuration == null
          ? _instance.configuration
          : (configuration as Query$Credentials$configuration),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$Credentials$configuration<TRes> get configuration {
    final local$configuration = _instance.configuration;
    return CopyWith$Query$Credentials$configuration(
      local$configuration,
      (e) => call(configuration: e),
    );
  }
}

class _CopyWithStubImpl$Query$Credentials<TRes>
    implements CopyWith$Query$Credentials<TRes> {
  _CopyWithStubImpl$Query$Credentials(this._res);

  TRes _res;

  call({Query$Credentials$configuration? configuration, String? $__typename}) =>
      _res;

  CopyWith$Query$Credentials$configuration<TRes> get configuration =>
      CopyWith$Query$Credentials$configuration.stub(_res);
}

const documentNodeQueryCredentials = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'Credentials'),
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
                  name: NameNode(value: 'general'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FieldNode(
                        name: NameNode(value: 'apiKey'),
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
Query$Credentials _parserFn$Query$Credentials(Map<String, dynamic> data) =>
    Query$Credentials.fromJson(data);
typedef OnQueryComplete$Query$Credentials = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$Credentials?,
);

class Options$Query$Credentials
    extends graphql.QueryOptions<Query$Credentials> {
  Options$Query$Credentials({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$Credentials? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$Credentials? onComplete,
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
                 data == null ? null : _parserFn$Query$Credentials(data),
               ),
         onError: onError,
         document: documentNodeQueryCredentials,
         parserFn: _parserFn$Query$Credentials,
       );

  final OnQueryComplete$Query$Credentials? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$Credentials
    extends graphql.WatchQueryOptions<Query$Credentials> {
  WatchOptions$Query$Credentials({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$Credentials? typedOptimisticResult,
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
         document: documentNodeQueryCredentials,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$Credentials,
       );
}

class FetchMoreOptions$Query$Credentials extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$Credentials({required graphql.UpdateQuery updateQuery})
    : super(updateQuery: updateQuery, document: documentNodeQueryCredentials);
}

extension ClientExtension$Query$Credentials on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$Credentials>> query$Credentials([
    Options$Query$Credentials? options,
  ]) async => await this.query(options ?? Options$Query$Credentials());

  graphql.ObservableQuery<Query$Credentials> watchQuery$Credentials([
    WatchOptions$Query$Credentials? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$Credentials());

  void writeQuery$Credentials({
    required Query$Credentials data,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryCredentials),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$Credentials? readQuery$Credentials({bool optimistic = true}) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryCredentials),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$Credentials.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$Credentials> useQuery$Credentials([
  Options$Query$Credentials? options,
]) => graphql_flutter.useQuery(options ?? Options$Query$Credentials());
graphql.ObservableQuery<Query$Credentials> useWatchQuery$Credentials([
  WatchOptions$Query$Credentials? options,
]) =>
    graphql_flutter.useWatchQuery(options ?? WatchOptions$Query$Credentials());

class Query$Credentials$Widget
    extends graphql_flutter.Query<Query$Credentials> {
  Query$Credentials$Widget({
    widgets.Key? key,
    Options$Query$Credentials? options,
    required graphql_flutter.QueryBuilder<Query$Credentials> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$Credentials(),
         builder: builder,
       );
}

class Query$Credentials$configuration {
  Query$Credentials$configuration({
    required this.general,
    this.$__typename = 'ConfigResult',
  });

  factory Query$Credentials$configuration.fromJson(Map<String, dynamic> json) {
    final l$general = json['general'];
    final l$$__typename = json['__typename'];
    return Query$Credentials$configuration(
      general: Query$Credentials$configuration$general.fromJson(
        (l$general as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$Credentials$configuration$general general;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$general = general;
    _resultData['general'] = l$general.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$general = general;
    final l$$__typename = $__typename;
    return Object.hashAll([l$general, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$Credentials$configuration ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$general = general;
    final lOther$general = other.general;
    if (l$general != lOther$general) {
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

extension UtilityExtension$Query$Credentials$configuration
    on Query$Credentials$configuration {
  CopyWith$Query$Credentials$configuration<Query$Credentials$configuration>
  get copyWith => CopyWith$Query$Credentials$configuration(this, (i) => i);
}

abstract class CopyWith$Query$Credentials$configuration<TRes> {
  factory CopyWith$Query$Credentials$configuration(
    Query$Credentials$configuration instance,
    TRes Function(Query$Credentials$configuration) then,
  ) = _CopyWithImpl$Query$Credentials$configuration;

  factory CopyWith$Query$Credentials$configuration.stub(TRes res) =
      _CopyWithStubImpl$Query$Credentials$configuration;

  TRes call({
    Query$Credentials$configuration$general? general,
    String? $__typename,
  });
  CopyWith$Query$Credentials$configuration$general<TRes> get general;
}

class _CopyWithImpl$Query$Credentials$configuration<TRes>
    implements CopyWith$Query$Credentials$configuration<TRes> {
  _CopyWithImpl$Query$Credentials$configuration(this._instance, this._then);

  final Query$Credentials$configuration _instance;

  final TRes Function(Query$Credentials$configuration) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? general = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$Credentials$configuration(
          general: general == _undefined || general == null
              ? _instance.general
              : (general as Query$Credentials$configuration$general),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );

  CopyWith$Query$Credentials$configuration$general<TRes> get general {
    final local$general = _instance.general;
    return CopyWith$Query$Credentials$configuration$general(
      local$general,
      (e) => call(general: e),
    );
  }
}

class _CopyWithStubImpl$Query$Credentials$configuration<TRes>
    implements CopyWith$Query$Credentials$configuration<TRes> {
  _CopyWithStubImpl$Query$Credentials$configuration(this._res);

  TRes _res;

  call({
    Query$Credentials$configuration$general? general,
    String? $__typename,
  }) => _res;

  CopyWith$Query$Credentials$configuration$general<TRes> get general =>
      CopyWith$Query$Credentials$configuration$general.stub(_res);
}

class Query$Credentials$configuration$general {
  Query$Credentials$configuration$general({
    required this.apiKey,
    this.$__typename = 'ConfigGeneralResult',
  });

  factory Query$Credentials$configuration$general.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$apiKey = json['apiKey'];
    final l$$__typename = json['__typename'];
    return Query$Credentials$configuration$general(
      apiKey: (l$apiKey as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String apiKey;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$apiKey = apiKey;
    _resultData['apiKey'] = l$apiKey;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$apiKey = apiKey;
    final l$$__typename = $__typename;
    return Object.hashAll([l$apiKey, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$Credentials$configuration$general ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$apiKey = apiKey;
    final lOther$apiKey = other.apiKey;
    if (l$apiKey != lOther$apiKey) {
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

extension UtilityExtension$Query$Credentials$configuration$general
    on Query$Credentials$configuration$general {
  CopyWith$Query$Credentials$configuration$general<
    Query$Credentials$configuration$general
  >
  get copyWith =>
      CopyWith$Query$Credentials$configuration$general(this, (i) => i);
}

abstract class CopyWith$Query$Credentials$configuration$general<TRes> {
  factory CopyWith$Query$Credentials$configuration$general(
    Query$Credentials$configuration$general instance,
    TRes Function(Query$Credentials$configuration$general) then,
  ) = _CopyWithImpl$Query$Credentials$configuration$general;

  factory CopyWith$Query$Credentials$configuration$general.stub(TRes res) =
      _CopyWithStubImpl$Query$Credentials$configuration$general;

  TRes call({String? apiKey, String? $__typename});
}

class _CopyWithImpl$Query$Credentials$configuration$general<TRes>
    implements CopyWith$Query$Credentials$configuration$general<TRes> {
  _CopyWithImpl$Query$Credentials$configuration$general(
    this._instance,
    this._then,
  );

  final Query$Credentials$configuration$general _instance;

  final TRes Function(Query$Credentials$configuration$general) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? apiKey = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$Credentials$configuration$general(
          apiKey: apiKey == _undefined || apiKey == null
              ? _instance.apiKey
              : (apiKey as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Query$Credentials$configuration$general<TRes>
    implements CopyWith$Query$Credentials$configuration$general<TRes> {
  _CopyWithStubImpl$Query$Credentials$configuration$general(this._res);

  TRes _res;

  call({String? apiKey, String? $__typename}) => _res;
}

class Variables$Mutation$GenerateApiKey {
  factory Variables$Mutation$GenerateApiKey({bool? clear}) =>
      Variables$Mutation$GenerateApiKey._({if (clear != null) r'clear': clear});

  Variables$Mutation$GenerateApiKey._(this._$data);

  factory Variables$Mutation$GenerateApiKey.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('clear')) {
      final l$clear = data['clear'];
      result$data['clear'] = (l$clear as bool?);
    }
    return Variables$Mutation$GenerateApiKey._(result$data);
  }

  Map<String, dynamic> _$data;

  bool? get clear => (_$data['clear'] as bool?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('clear')) {
      final l$clear = clear;
      result$data['clear'] = l$clear;
    }
    return result$data;
  }

  CopyWith$Variables$Mutation$GenerateApiKey<Variables$Mutation$GenerateApiKey>
  get copyWith => CopyWith$Variables$Mutation$GenerateApiKey(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$GenerateApiKey ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$clear = clear;
    final lOther$clear = other.clear;
    if (_$data.containsKey('clear') != other._$data.containsKey('clear')) {
      return false;
    }
    if (l$clear != lOther$clear) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$clear = clear;
    return Object.hashAll([_$data.containsKey('clear') ? l$clear : const {}]);
  }
}

abstract class CopyWith$Variables$Mutation$GenerateApiKey<TRes> {
  factory CopyWith$Variables$Mutation$GenerateApiKey(
    Variables$Mutation$GenerateApiKey instance,
    TRes Function(Variables$Mutation$GenerateApiKey) then,
  ) = _CopyWithImpl$Variables$Mutation$GenerateApiKey;

  factory CopyWith$Variables$Mutation$GenerateApiKey.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$GenerateApiKey;

  TRes call({bool? clear});
}

class _CopyWithImpl$Variables$Mutation$GenerateApiKey<TRes>
    implements CopyWith$Variables$Mutation$GenerateApiKey<TRes> {
  _CopyWithImpl$Variables$Mutation$GenerateApiKey(this._instance, this._then);

  final Variables$Mutation$GenerateApiKey _instance;

  final TRes Function(Variables$Mutation$GenerateApiKey) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? clear = _undefined}) => _then(
    Variables$Mutation$GenerateApiKey._({
      ..._instance._$data,
      if (clear != _undefined) 'clear': (clear as bool?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$GenerateApiKey<TRes>
    implements CopyWith$Variables$Mutation$GenerateApiKey<TRes> {
  _CopyWithStubImpl$Variables$Mutation$GenerateApiKey(this._res);

  TRes _res;

  call({bool? clear}) => _res;
}

class Mutation$GenerateApiKey {
  Mutation$GenerateApiKey({
    required this.generateAPIKey,
    this.$__typename = 'Mutation',
  });

  factory Mutation$GenerateApiKey.fromJson(Map<String, dynamic> json) {
    final l$generateAPIKey = json['generateAPIKey'];
    final l$$__typename = json['__typename'];
    return Mutation$GenerateApiKey(
      generateAPIKey: (l$generateAPIKey as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String generateAPIKey;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$generateAPIKey = generateAPIKey;
    _resultData['generateAPIKey'] = l$generateAPIKey;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$generateAPIKey = generateAPIKey;
    final l$$__typename = $__typename;
    return Object.hashAll([l$generateAPIKey, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$GenerateApiKey || runtimeType != other.runtimeType) {
      return false;
    }
    final l$generateAPIKey = generateAPIKey;
    final lOther$generateAPIKey = other.generateAPIKey;
    if (l$generateAPIKey != lOther$generateAPIKey) {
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

extension UtilityExtension$Mutation$GenerateApiKey on Mutation$GenerateApiKey {
  CopyWith$Mutation$GenerateApiKey<Mutation$GenerateApiKey> get copyWith =>
      CopyWith$Mutation$GenerateApiKey(this, (i) => i);
}

abstract class CopyWith$Mutation$GenerateApiKey<TRes> {
  factory CopyWith$Mutation$GenerateApiKey(
    Mutation$GenerateApiKey instance,
    TRes Function(Mutation$GenerateApiKey) then,
  ) = _CopyWithImpl$Mutation$GenerateApiKey;

  factory CopyWith$Mutation$GenerateApiKey.stub(TRes res) =
      _CopyWithStubImpl$Mutation$GenerateApiKey;

  TRes call({String? generateAPIKey, String? $__typename});
}

class _CopyWithImpl$Mutation$GenerateApiKey<TRes>
    implements CopyWith$Mutation$GenerateApiKey<TRes> {
  _CopyWithImpl$Mutation$GenerateApiKey(this._instance, this._then);

  final Mutation$GenerateApiKey _instance;

  final TRes Function(Mutation$GenerateApiKey) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? generateAPIKey = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$GenerateApiKey(
      generateAPIKey: generateAPIKey == _undefined || generateAPIKey == null
          ? _instance.generateAPIKey
          : (generateAPIKey as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Mutation$GenerateApiKey<TRes>
    implements CopyWith$Mutation$GenerateApiKey<TRes> {
  _CopyWithStubImpl$Mutation$GenerateApiKey(this._res);

  TRes _res;

  call({String? generateAPIKey, String? $__typename}) => _res;
}

const documentNodeMutationGenerateApiKey = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'GenerateApiKey'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'clear')),
          type: NamedTypeNode(
            name: NameNode(value: 'Boolean'),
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
            name: NameNode(value: 'generateAPIKey'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'input'),
                value: ObjectValueNode(
                  fields: [
                    ObjectFieldNode(
                      name: NameNode(value: 'clear'),
                      value: VariableNode(name: NameNode(value: 'clear')),
                    ),
                  ],
                ),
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
Mutation$GenerateApiKey _parserFn$Mutation$GenerateApiKey(
  Map<String, dynamic> data,
) => Mutation$GenerateApiKey.fromJson(data);
typedef OnMutationCompleted$Mutation$GenerateApiKey = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$GenerateApiKey?,
);

class Options$Mutation$GenerateApiKey
    extends graphql.MutationOptions<Mutation$GenerateApiKey> {
  Options$Mutation$GenerateApiKey({
    String? operationName,
    Variables$Mutation$GenerateApiKey? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$GenerateApiKey? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$GenerateApiKey? onCompleted,
    graphql.OnMutationUpdate<Mutation$GenerateApiKey>? update,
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
                 data == null ? null : _parserFn$Mutation$GenerateApiKey(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationGenerateApiKey,
         parserFn: _parserFn$Mutation$GenerateApiKey,
       );

  final OnMutationCompleted$Mutation$GenerateApiKey? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$GenerateApiKey
    extends graphql.WatchQueryOptions<Mutation$GenerateApiKey> {
  WatchOptions$Mutation$GenerateApiKey({
    String? operationName,
    Variables$Mutation$GenerateApiKey? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$GenerateApiKey? typedOptimisticResult,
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
         document: documentNodeMutationGenerateApiKey,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$GenerateApiKey,
       );
}

extension ClientExtension$Mutation$GenerateApiKey on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$GenerateApiKey>> mutate$GenerateApiKey([
    Options$Mutation$GenerateApiKey? options,
  ]) async => await this.mutate(options ?? Options$Mutation$GenerateApiKey());

  graphql.ObservableQuery<Mutation$GenerateApiKey>
  watchMutation$GenerateApiKey([
    WatchOptions$Mutation$GenerateApiKey? options,
  ]) => this.watchMutation(options ?? WatchOptions$Mutation$GenerateApiKey());
}

class Mutation$GenerateApiKey$HookResult {
  Mutation$GenerateApiKey$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$GenerateApiKey runMutation;

  final graphql.QueryResult<Mutation$GenerateApiKey> result;
}

Mutation$GenerateApiKey$HookResult useMutation$GenerateApiKey([
  WidgetOptions$Mutation$GenerateApiKey? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$GenerateApiKey(),
  );
  return Mutation$GenerateApiKey$HookResult(
    ({variables, optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables?.toJson() ?? const {},
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$GenerateApiKey>
useWatchMutation$GenerateApiKey([
  WatchOptions$Mutation$GenerateApiKey? options,
]) => graphql_flutter.useWatchMutation(
  options ?? WatchOptions$Mutation$GenerateApiKey(),
);

class WidgetOptions$Mutation$GenerateApiKey
    extends graphql.MutationOptions<Mutation$GenerateApiKey> {
  WidgetOptions$Mutation$GenerateApiKey({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$GenerateApiKey? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$GenerateApiKey? onCompleted,
    graphql.OnMutationUpdate<Mutation$GenerateApiKey>? update,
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
                 data == null ? null : _parserFn$Mutation$GenerateApiKey(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationGenerateApiKey,
         parserFn: _parserFn$Mutation$GenerateApiKey,
       );

  final OnMutationCompleted$Mutation$GenerateApiKey? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$GenerateApiKey =
    graphql.MultiSourceResult<Mutation$GenerateApiKey> Function({
      Variables$Mutation$GenerateApiKey? variables,
      Object? optimisticResult,
      Mutation$GenerateApiKey? typedOptimisticResult,
    });
typedef Builder$Mutation$GenerateApiKey = widgets.Widget Function(
  RunMutation$Mutation$GenerateApiKey,
  graphql.QueryResult<Mutation$GenerateApiKey>?,
);

class Mutation$GenerateApiKey$Widget
    extends graphql_flutter.Mutation<Mutation$GenerateApiKey> {
  Mutation$GenerateApiKey$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$GenerateApiKey? options,
    required Builder$Mutation$GenerateApiKey builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$GenerateApiKey(),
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
