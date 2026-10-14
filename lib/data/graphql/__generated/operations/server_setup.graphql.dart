import '../schema/types/config.graphql.dart';
import '../schema/types/job.graphql.dart';
import '../schema/types/metadata.graphql.dart';

import 'dart:async';

import 'package:flutter/widgets.dart' as widgets;
import 'package:gql/ast.dart';
import 'package:graphql/client.dart' as graphql;
import 'package:graphql_flutter/graphql_flutter.dart' as graphql_flutter;

class Query$ServerSetupStatus {
  Query$ServerSetupStatus({
    required this.systemStatus,
    required this.configuration,
    this.$__typename = 'Query',
  });

  factory Query$ServerSetupStatus.fromJson(Map<String, dynamic> json) {
    final l$systemStatus = json['systemStatus'];
    final l$configuration = json['configuration'];
    final l$$__typename = json['__typename'];
    return Query$ServerSetupStatus(
      systemStatus: Query$ServerSetupStatus$systemStatus.fromJson(
        (l$systemStatus as Map<String, dynamic>),
      ),
      configuration: Query$ServerSetupStatus$configuration.fromJson(
        (l$configuration as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$ServerSetupStatus$systemStatus systemStatus;

  final Query$ServerSetupStatus$configuration configuration;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$systemStatus = systemStatus;
    _resultData['systemStatus'] = l$systemStatus.toJson();
    final l$configuration = configuration;
    _resultData['configuration'] = l$configuration.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$systemStatus = systemStatus;
    final l$configuration = configuration;
    final l$$__typename = $__typename;
    return Object.hashAll([l$systemStatus, l$configuration, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$ServerSetupStatus || runtimeType != other.runtimeType) {
      return false;
    }
    final l$systemStatus = systemStatus;
    final lOther$systemStatus = other.systemStatus;
    if (l$systemStatus != lOther$systemStatus) {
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

extension UtilityExtension$Query$ServerSetupStatus on Query$ServerSetupStatus {
  CopyWith$Query$ServerSetupStatus<Query$ServerSetupStatus> get copyWith =>
      CopyWith$Query$ServerSetupStatus(this, (i) => i);
}

abstract class CopyWith$Query$ServerSetupStatus<TRes> {
  factory CopyWith$Query$ServerSetupStatus(
    Query$ServerSetupStatus instance,
    TRes Function(Query$ServerSetupStatus) then,
  ) = _CopyWithImpl$Query$ServerSetupStatus;

  factory CopyWith$Query$ServerSetupStatus.stub(TRes res) =
      _CopyWithStubImpl$Query$ServerSetupStatus;

  TRes call({
    Query$ServerSetupStatus$systemStatus? systemStatus,
    Query$ServerSetupStatus$configuration? configuration,
    String? $__typename,
  });
  CopyWith$Query$ServerSetupStatus$systemStatus<TRes> get systemStatus;
  CopyWith$Query$ServerSetupStatus$configuration<TRes> get configuration;
}

class _CopyWithImpl$Query$ServerSetupStatus<TRes>
    implements CopyWith$Query$ServerSetupStatus<TRes> {
  _CopyWithImpl$Query$ServerSetupStatus(this._instance, this._then);

  final Query$ServerSetupStatus _instance;

  final TRes Function(Query$ServerSetupStatus) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? systemStatus = _undefined,
    Object? configuration = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$ServerSetupStatus(
      systemStatus: systemStatus == _undefined || systemStatus == null
          ? _instance.systemStatus
          : (systemStatus as Query$ServerSetupStatus$systemStatus),
      configuration: configuration == _undefined || configuration == null
          ? _instance.configuration
          : (configuration as Query$ServerSetupStatus$configuration),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$ServerSetupStatus$systemStatus<TRes> get systemStatus {
    final local$systemStatus = _instance.systemStatus;
    return CopyWith$Query$ServerSetupStatus$systemStatus(
      local$systemStatus,
      (e) => call(systemStatus: e),
    );
  }

  CopyWith$Query$ServerSetupStatus$configuration<TRes> get configuration {
    final local$configuration = _instance.configuration;
    return CopyWith$Query$ServerSetupStatus$configuration(
      local$configuration,
      (e) => call(configuration: e),
    );
  }
}

class _CopyWithStubImpl$Query$ServerSetupStatus<TRes>
    implements CopyWith$Query$ServerSetupStatus<TRes> {
  _CopyWithStubImpl$Query$ServerSetupStatus(this._res);

  TRes _res;

  call({
    Query$ServerSetupStatus$systemStatus? systemStatus,
    Query$ServerSetupStatus$configuration? configuration,
    String? $__typename,
  }) => _res;

  CopyWith$Query$ServerSetupStatus$systemStatus<TRes> get systemStatus =>
      CopyWith$Query$ServerSetupStatus$systemStatus.stub(_res);

  CopyWith$Query$ServerSetupStatus$configuration<TRes> get configuration =>
      CopyWith$Query$ServerSetupStatus$configuration.stub(_res);
}

const documentNodeQueryServerSetupStatus = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'ServerSetupStatus'),
      variableDefinitions: [],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'systemStatus'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'status'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'appSchema'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'databaseSchema'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'databasePath'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'configPath'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'os'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'workingDir'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'homeDir'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'ffmpegPath'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'ffprobePath'),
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
                        name: NameNode(value: 'databasePath'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'generatedPath'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'cachePath'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'blobsPath'),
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
Query$ServerSetupStatus _parserFn$Query$ServerSetupStatus(
  Map<String, dynamic> data,
) => Query$ServerSetupStatus.fromJson(data);
typedef OnQueryComplete$Query$ServerSetupStatus = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$ServerSetupStatus?,
);

class Options$Query$ServerSetupStatus
    extends graphql.QueryOptions<Query$ServerSetupStatus> {
  Options$Query$ServerSetupStatus({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$ServerSetupStatus? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$ServerSetupStatus? onComplete,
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
                 data == null ? null : _parserFn$Query$ServerSetupStatus(data),
               ),
         onError: onError,
         document: documentNodeQueryServerSetupStatus,
         parserFn: _parserFn$Query$ServerSetupStatus,
       );

  final OnQueryComplete$Query$ServerSetupStatus? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$ServerSetupStatus
    extends graphql.WatchQueryOptions<Query$ServerSetupStatus> {
  WatchOptions$Query$ServerSetupStatus({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$ServerSetupStatus? typedOptimisticResult,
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
         document: documentNodeQueryServerSetupStatus,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$ServerSetupStatus,
       );
}

class FetchMoreOptions$Query$ServerSetupStatus
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$ServerSetupStatus({
    required graphql.UpdateQuery updateQuery,
  }) : super(
         updateQuery: updateQuery,
         document: documentNodeQueryServerSetupStatus,
       );
}

extension ClientExtension$Query$ServerSetupStatus on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$ServerSetupStatus>> query$ServerSetupStatus([
    Options$Query$ServerSetupStatus? options,
  ]) async => await this.query(options ?? Options$Query$ServerSetupStatus());

  graphql.ObservableQuery<Query$ServerSetupStatus>
  watchQuery$ServerSetupStatus([
    WatchOptions$Query$ServerSetupStatus? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$ServerSetupStatus());

  void writeQuery$ServerSetupStatus({
    required Query$ServerSetupStatus data,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(
        document: documentNodeQueryServerSetupStatus,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$ServerSetupStatus? readQuery$ServerSetupStatus({
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryServerSetupStatus,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$ServerSetupStatus.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$ServerSetupStatus>
useQuery$ServerSetupStatus([Options$Query$ServerSetupStatus? options]) =>
    graphql_flutter.useQuery(options ?? Options$Query$ServerSetupStatus());
graphql.ObservableQuery<Query$ServerSetupStatus>
useWatchQuery$ServerSetupStatus([
  WatchOptions$Query$ServerSetupStatus? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$ServerSetupStatus(),
);

class Query$ServerSetupStatus$Widget
    extends graphql_flutter.Query<Query$ServerSetupStatus> {
  Query$ServerSetupStatus$Widget({
    widgets.Key? key,
    Options$Query$ServerSetupStatus? options,
    required graphql_flutter.QueryBuilder<Query$ServerSetupStatus> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$ServerSetupStatus(),
         builder: builder,
       );
}

class Query$ServerSetupStatus$systemStatus {
  Query$ServerSetupStatus$systemStatus({
    required this.status,
    required this.appSchema,
    this.databaseSchema,
    this.databasePath,
    this.configPath,
    required this.os,
    required this.workingDir,
    required this.homeDir,
    this.ffmpegPath,
    this.ffprobePath,
    this.$__typename = 'SystemStatus',
  });

  factory Query$ServerSetupStatus$systemStatus.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$status = json['status'];
    final l$appSchema = json['appSchema'];
    final l$databaseSchema = json['databaseSchema'];
    final l$databasePath = json['databasePath'];
    final l$configPath = json['configPath'];
    final l$os = json['os'];
    final l$workingDir = json['workingDir'];
    final l$homeDir = json['homeDir'];
    final l$ffmpegPath = json['ffmpegPath'];
    final l$ffprobePath = json['ffprobePath'];
    final l$$__typename = json['__typename'];
    return Query$ServerSetupStatus$systemStatus(
      status: fromJson$Enum$SystemStatusEnum((l$status as String)),
      appSchema: (l$appSchema as int),
      databaseSchema: (l$databaseSchema as int?),
      databasePath: (l$databasePath as String?),
      configPath: (l$configPath as String?),
      os: (l$os as String),
      workingDir: (l$workingDir as String),
      homeDir: (l$homeDir as String),
      ffmpegPath: (l$ffmpegPath as String?),
      ffprobePath: (l$ffprobePath as String?),
      $__typename: (l$$__typename as String),
    );
  }

  final Enum$SystemStatusEnum status;

  final int appSchema;

  final int? databaseSchema;

  final String? databasePath;

  final String? configPath;

  final String os;

  final String workingDir;

  final String homeDir;

  final String? ffmpegPath;

  final String? ffprobePath;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$status = status;
    _resultData['status'] = toJson$Enum$SystemStatusEnum(l$status);
    final l$appSchema = appSchema;
    _resultData['appSchema'] = l$appSchema;
    final l$databaseSchema = databaseSchema;
    _resultData['databaseSchema'] = l$databaseSchema;
    final l$databasePath = databasePath;
    _resultData['databasePath'] = l$databasePath;
    final l$configPath = configPath;
    _resultData['configPath'] = l$configPath;
    final l$os = os;
    _resultData['os'] = l$os;
    final l$workingDir = workingDir;
    _resultData['workingDir'] = l$workingDir;
    final l$homeDir = homeDir;
    _resultData['homeDir'] = l$homeDir;
    final l$ffmpegPath = ffmpegPath;
    _resultData['ffmpegPath'] = l$ffmpegPath;
    final l$ffprobePath = ffprobePath;
    _resultData['ffprobePath'] = l$ffprobePath;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$status = status;
    final l$appSchema = appSchema;
    final l$databaseSchema = databaseSchema;
    final l$databasePath = databasePath;
    final l$configPath = configPath;
    final l$os = os;
    final l$workingDir = workingDir;
    final l$homeDir = homeDir;
    final l$ffmpegPath = ffmpegPath;
    final l$ffprobePath = ffprobePath;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$status,
      l$appSchema,
      l$databaseSchema,
      l$databasePath,
      l$configPath,
      l$os,
      l$workingDir,
      l$homeDir,
      l$ffmpegPath,
      l$ffprobePath,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$ServerSetupStatus$systemStatus ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$status = status;
    final lOther$status = other.status;
    if (l$status != lOther$status) {
      return false;
    }
    final l$appSchema = appSchema;
    final lOther$appSchema = other.appSchema;
    if (l$appSchema != lOther$appSchema) {
      return false;
    }
    final l$databaseSchema = databaseSchema;
    final lOther$databaseSchema = other.databaseSchema;
    if (l$databaseSchema != lOther$databaseSchema) {
      return false;
    }
    final l$databasePath = databasePath;
    final lOther$databasePath = other.databasePath;
    if (l$databasePath != lOther$databasePath) {
      return false;
    }
    final l$configPath = configPath;
    final lOther$configPath = other.configPath;
    if (l$configPath != lOther$configPath) {
      return false;
    }
    final l$os = os;
    final lOther$os = other.os;
    if (l$os != lOther$os) {
      return false;
    }
    final l$workingDir = workingDir;
    final lOther$workingDir = other.workingDir;
    if (l$workingDir != lOther$workingDir) {
      return false;
    }
    final l$homeDir = homeDir;
    final lOther$homeDir = other.homeDir;
    if (l$homeDir != lOther$homeDir) {
      return false;
    }
    final l$ffmpegPath = ffmpegPath;
    final lOther$ffmpegPath = other.ffmpegPath;
    if (l$ffmpegPath != lOther$ffmpegPath) {
      return false;
    }
    final l$ffprobePath = ffprobePath;
    final lOther$ffprobePath = other.ffprobePath;
    if (l$ffprobePath != lOther$ffprobePath) {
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

extension UtilityExtension$Query$ServerSetupStatus$systemStatus
    on Query$ServerSetupStatus$systemStatus {
  CopyWith$Query$ServerSetupStatus$systemStatus<
    Query$ServerSetupStatus$systemStatus
  >
  get copyWith => CopyWith$Query$ServerSetupStatus$systemStatus(this, (i) => i);
}

abstract class CopyWith$Query$ServerSetupStatus$systemStatus<TRes> {
  factory CopyWith$Query$ServerSetupStatus$systemStatus(
    Query$ServerSetupStatus$systemStatus instance,
    TRes Function(Query$ServerSetupStatus$systemStatus) then,
  ) = _CopyWithImpl$Query$ServerSetupStatus$systemStatus;

  factory CopyWith$Query$ServerSetupStatus$systemStatus.stub(TRes res) =
      _CopyWithStubImpl$Query$ServerSetupStatus$systemStatus;

  TRes call({
    Enum$SystemStatusEnum? status,
    int? appSchema,
    int? databaseSchema,
    String? databasePath,
    String? configPath,
    String? os,
    String? workingDir,
    String? homeDir,
    String? ffmpegPath,
    String? ffprobePath,
    String? $__typename,
  });
}

class _CopyWithImpl$Query$ServerSetupStatus$systemStatus<TRes>
    implements CopyWith$Query$ServerSetupStatus$systemStatus<TRes> {
  _CopyWithImpl$Query$ServerSetupStatus$systemStatus(
    this._instance,
    this._then,
  );

  final Query$ServerSetupStatus$systemStatus _instance;

  final TRes Function(Query$ServerSetupStatus$systemStatus) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? status = _undefined,
    Object? appSchema = _undefined,
    Object? databaseSchema = _undefined,
    Object? databasePath = _undefined,
    Object? configPath = _undefined,
    Object? os = _undefined,
    Object? workingDir = _undefined,
    Object? homeDir = _undefined,
    Object? ffmpegPath = _undefined,
    Object? ffprobePath = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$ServerSetupStatus$systemStatus(
      status: status == _undefined || status == null
          ? _instance.status
          : (status as Enum$SystemStatusEnum),
      appSchema: appSchema == _undefined || appSchema == null
          ? _instance.appSchema
          : (appSchema as int),
      databaseSchema: databaseSchema == _undefined
          ? _instance.databaseSchema
          : (databaseSchema as int?),
      databasePath: databasePath == _undefined
          ? _instance.databasePath
          : (databasePath as String?),
      configPath: configPath == _undefined
          ? _instance.configPath
          : (configPath as String?),
      os: os == _undefined || os == null ? _instance.os : (os as String),
      workingDir: workingDir == _undefined || workingDir == null
          ? _instance.workingDir
          : (workingDir as String),
      homeDir: homeDir == _undefined || homeDir == null
          ? _instance.homeDir
          : (homeDir as String),
      ffmpegPath: ffmpegPath == _undefined
          ? _instance.ffmpegPath
          : (ffmpegPath as String?),
      ffprobePath: ffprobePath == _undefined
          ? _instance.ffprobePath
          : (ffprobePath as String?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$ServerSetupStatus$systemStatus<TRes>
    implements CopyWith$Query$ServerSetupStatus$systemStatus<TRes> {
  _CopyWithStubImpl$Query$ServerSetupStatus$systemStatus(this._res);

  TRes _res;

  call({
    Enum$SystemStatusEnum? status,
    int? appSchema,
    int? databaseSchema,
    String? databasePath,
    String? configPath,
    String? os,
    String? workingDir,
    String? homeDir,
    String? ffmpegPath,
    String? ffprobePath,
    String? $__typename,
  }) => _res;
}

class Query$ServerSetupStatus$configuration {
  Query$ServerSetupStatus$configuration({
    required this.general,
    this.$__typename = 'ConfigResult',
  });

  factory Query$ServerSetupStatus$configuration.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$general = json['general'];
    final l$$__typename = json['__typename'];
    return Query$ServerSetupStatus$configuration(
      general: Query$ServerSetupStatus$configuration$general.fromJson(
        (l$general as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$ServerSetupStatus$configuration$general general;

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
    if (other is! Query$ServerSetupStatus$configuration ||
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

extension UtilityExtension$Query$ServerSetupStatus$configuration
    on Query$ServerSetupStatus$configuration {
  CopyWith$Query$ServerSetupStatus$configuration<
    Query$ServerSetupStatus$configuration
  >
  get copyWith =>
      CopyWith$Query$ServerSetupStatus$configuration(this, (i) => i);
}

abstract class CopyWith$Query$ServerSetupStatus$configuration<TRes> {
  factory CopyWith$Query$ServerSetupStatus$configuration(
    Query$ServerSetupStatus$configuration instance,
    TRes Function(Query$ServerSetupStatus$configuration) then,
  ) = _CopyWithImpl$Query$ServerSetupStatus$configuration;

  factory CopyWith$Query$ServerSetupStatus$configuration.stub(TRes res) =
      _CopyWithStubImpl$Query$ServerSetupStatus$configuration;

  TRes call({
    Query$ServerSetupStatus$configuration$general? general,
    String? $__typename,
  });
  CopyWith$Query$ServerSetupStatus$configuration$general<TRes> get general;
}

class _CopyWithImpl$Query$ServerSetupStatus$configuration<TRes>
    implements CopyWith$Query$ServerSetupStatus$configuration<TRes> {
  _CopyWithImpl$Query$ServerSetupStatus$configuration(
    this._instance,
    this._then,
  );

  final Query$ServerSetupStatus$configuration _instance;

  final TRes Function(Query$ServerSetupStatus$configuration) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? general = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$ServerSetupStatus$configuration(
          general: general == _undefined || general == null
              ? _instance.general
              : (general as Query$ServerSetupStatus$configuration$general),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );

  CopyWith$Query$ServerSetupStatus$configuration$general<TRes> get general {
    final local$general = _instance.general;
    return CopyWith$Query$ServerSetupStatus$configuration$general(
      local$general,
      (e) => call(general: e),
    );
  }
}

class _CopyWithStubImpl$Query$ServerSetupStatus$configuration<TRes>
    implements CopyWith$Query$ServerSetupStatus$configuration<TRes> {
  _CopyWithStubImpl$Query$ServerSetupStatus$configuration(this._res);

  TRes _res;

  call({
    Query$ServerSetupStatus$configuration$general? general,
    String? $__typename,
  }) => _res;

  CopyWith$Query$ServerSetupStatus$configuration$general<TRes> get general =>
      CopyWith$Query$ServerSetupStatus$configuration$general.stub(_res);
}

class Query$ServerSetupStatus$configuration$general {
  Query$ServerSetupStatus$configuration$general({
    required this.databasePath,
    required this.generatedPath,
    required this.cachePath,
    required this.blobsPath,
    this.$__typename = 'ConfigGeneralResult',
  });

  factory Query$ServerSetupStatus$configuration$general.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$databasePath = json['databasePath'];
    final l$generatedPath = json['generatedPath'];
    final l$cachePath = json['cachePath'];
    final l$blobsPath = json['blobsPath'];
    final l$$__typename = json['__typename'];
    return Query$ServerSetupStatus$configuration$general(
      databasePath: (l$databasePath as String),
      generatedPath: (l$generatedPath as String),
      cachePath: (l$cachePath as String),
      blobsPath: (l$blobsPath as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String databasePath;

  final String generatedPath;

  final String cachePath;

  final String blobsPath;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$databasePath = databasePath;
    _resultData['databasePath'] = l$databasePath;
    final l$generatedPath = generatedPath;
    _resultData['generatedPath'] = l$generatedPath;
    final l$cachePath = cachePath;
    _resultData['cachePath'] = l$cachePath;
    final l$blobsPath = blobsPath;
    _resultData['blobsPath'] = l$blobsPath;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$databasePath = databasePath;
    final l$generatedPath = generatedPath;
    final l$cachePath = cachePath;
    final l$blobsPath = blobsPath;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$databasePath,
      l$generatedPath,
      l$cachePath,
      l$blobsPath,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$ServerSetupStatus$configuration$general ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$databasePath = databasePath;
    final lOther$databasePath = other.databasePath;
    if (l$databasePath != lOther$databasePath) {
      return false;
    }
    final l$generatedPath = generatedPath;
    final lOther$generatedPath = other.generatedPath;
    if (l$generatedPath != lOther$generatedPath) {
      return false;
    }
    final l$cachePath = cachePath;
    final lOther$cachePath = other.cachePath;
    if (l$cachePath != lOther$cachePath) {
      return false;
    }
    final l$blobsPath = blobsPath;
    final lOther$blobsPath = other.blobsPath;
    if (l$blobsPath != lOther$blobsPath) {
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

extension UtilityExtension$Query$ServerSetupStatus$configuration$general
    on Query$ServerSetupStatus$configuration$general {
  CopyWith$Query$ServerSetupStatus$configuration$general<
    Query$ServerSetupStatus$configuration$general
  >
  get copyWith =>
      CopyWith$Query$ServerSetupStatus$configuration$general(this, (i) => i);
}

abstract class CopyWith$Query$ServerSetupStatus$configuration$general<TRes> {
  factory CopyWith$Query$ServerSetupStatus$configuration$general(
    Query$ServerSetupStatus$configuration$general instance,
    TRes Function(Query$ServerSetupStatus$configuration$general) then,
  ) = _CopyWithImpl$Query$ServerSetupStatus$configuration$general;

  factory CopyWith$Query$ServerSetupStatus$configuration$general.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$ServerSetupStatus$configuration$general;

  TRes call({
    String? databasePath,
    String? generatedPath,
    String? cachePath,
    String? blobsPath,
    String? $__typename,
  });
}

class _CopyWithImpl$Query$ServerSetupStatus$configuration$general<TRes>
    implements CopyWith$Query$ServerSetupStatus$configuration$general<TRes> {
  _CopyWithImpl$Query$ServerSetupStatus$configuration$general(
    this._instance,
    this._then,
  );

  final Query$ServerSetupStatus$configuration$general _instance;

  final TRes Function(Query$ServerSetupStatus$configuration$general) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? databasePath = _undefined,
    Object? generatedPath = _undefined,
    Object? cachePath = _undefined,
    Object? blobsPath = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$ServerSetupStatus$configuration$general(
      databasePath: databasePath == _undefined || databasePath == null
          ? _instance.databasePath
          : (databasePath as String),
      generatedPath: generatedPath == _undefined || generatedPath == null
          ? _instance.generatedPath
          : (generatedPath as String),
      cachePath: cachePath == _undefined || cachePath == null
          ? _instance.cachePath
          : (cachePath as String),
      blobsPath: blobsPath == _undefined || blobsPath == null
          ? _instance.blobsPath
          : (blobsPath as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$ServerSetupStatus$configuration$general<TRes>
    implements CopyWith$Query$ServerSetupStatus$configuration$general<TRes> {
  _CopyWithStubImpl$Query$ServerSetupStatus$configuration$general(this._res);

  TRes _res;

  call({
    String? databasePath,
    String? generatedPath,
    String? cachePath,
    String? blobsPath,
    String? $__typename,
  }) => _res;
}

class Variables$Query$ServerSetupDirectory {
  factory Variables$Query$ServerSetupDirectory({String? path}) =>
      Variables$Query$ServerSetupDirectory._({if (path != null) r'path': path});

  Variables$Query$ServerSetupDirectory._(this._$data);

  factory Variables$Query$ServerSetupDirectory.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('path')) {
      final l$path = data['path'];
      result$data['path'] = (l$path as String?);
    }
    return Variables$Query$ServerSetupDirectory._(result$data);
  }

  Map<String, dynamic> _$data;

  String? get path => (_$data['path'] as String?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('path')) {
      final l$path = path;
      result$data['path'] = l$path;
    }
    return result$data;
  }

  CopyWith$Variables$Query$ServerSetupDirectory<
    Variables$Query$ServerSetupDirectory
  >
  get copyWith => CopyWith$Variables$Query$ServerSetupDirectory(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$ServerSetupDirectory ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$path = path;
    final lOther$path = other.path;
    if (_$data.containsKey('path') != other._$data.containsKey('path')) {
      return false;
    }
    if (l$path != lOther$path) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$path = path;
    return Object.hashAll([_$data.containsKey('path') ? l$path : const {}]);
  }
}

abstract class CopyWith$Variables$Query$ServerSetupDirectory<TRes> {
  factory CopyWith$Variables$Query$ServerSetupDirectory(
    Variables$Query$ServerSetupDirectory instance,
    TRes Function(Variables$Query$ServerSetupDirectory) then,
  ) = _CopyWithImpl$Variables$Query$ServerSetupDirectory;

  factory CopyWith$Variables$Query$ServerSetupDirectory.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$ServerSetupDirectory;

  TRes call({String? path});
}

class _CopyWithImpl$Variables$Query$ServerSetupDirectory<TRes>
    implements CopyWith$Variables$Query$ServerSetupDirectory<TRes> {
  _CopyWithImpl$Variables$Query$ServerSetupDirectory(
    this._instance,
    this._then,
  );

  final Variables$Query$ServerSetupDirectory _instance;

  final TRes Function(Variables$Query$ServerSetupDirectory) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? path = _undefined}) => _then(
    Variables$Query$ServerSetupDirectory._({
      ..._instance._$data,
      if (path != _undefined) 'path': (path as String?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$ServerSetupDirectory<TRes>
    implements CopyWith$Variables$Query$ServerSetupDirectory<TRes> {
  _CopyWithStubImpl$Variables$Query$ServerSetupDirectory(this._res);

  TRes _res;

  call({String? path}) => _res;
}

class Query$ServerSetupDirectory {
  Query$ServerSetupDirectory({
    required this.directory,
    this.$__typename = 'Query',
  });

  factory Query$ServerSetupDirectory.fromJson(Map<String, dynamic> json) {
    final l$directory = json['directory'];
    final l$$__typename = json['__typename'];
    return Query$ServerSetupDirectory(
      directory: Query$ServerSetupDirectory$directory.fromJson(
        (l$directory as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$ServerSetupDirectory$directory directory;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$directory = directory;
    _resultData['directory'] = l$directory.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$directory = directory;
    final l$$__typename = $__typename;
    return Object.hashAll([l$directory, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$ServerSetupDirectory ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$directory = directory;
    final lOther$directory = other.directory;
    if (l$directory != lOther$directory) {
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

extension UtilityExtension$Query$ServerSetupDirectory
    on Query$ServerSetupDirectory {
  CopyWith$Query$ServerSetupDirectory<Query$ServerSetupDirectory>
  get copyWith => CopyWith$Query$ServerSetupDirectory(this, (i) => i);
}

abstract class CopyWith$Query$ServerSetupDirectory<TRes> {
  factory CopyWith$Query$ServerSetupDirectory(
    Query$ServerSetupDirectory instance,
    TRes Function(Query$ServerSetupDirectory) then,
  ) = _CopyWithImpl$Query$ServerSetupDirectory;

  factory CopyWith$Query$ServerSetupDirectory.stub(TRes res) =
      _CopyWithStubImpl$Query$ServerSetupDirectory;

  TRes call({
    Query$ServerSetupDirectory$directory? directory,
    String? $__typename,
  });
  CopyWith$Query$ServerSetupDirectory$directory<TRes> get directory;
}

class _CopyWithImpl$Query$ServerSetupDirectory<TRes>
    implements CopyWith$Query$ServerSetupDirectory<TRes> {
  _CopyWithImpl$Query$ServerSetupDirectory(this._instance, this._then);

  final Query$ServerSetupDirectory _instance;

  final TRes Function(Query$ServerSetupDirectory) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? directory = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$ServerSetupDirectory(
      directory: directory == _undefined || directory == null
          ? _instance.directory
          : (directory as Query$ServerSetupDirectory$directory),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$ServerSetupDirectory$directory<TRes> get directory {
    final local$directory = _instance.directory;
    return CopyWith$Query$ServerSetupDirectory$directory(
      local$directory,
      (e) => call(directory: e),
    );
  }
}

class _CopyWithStubImpl$Query$ServerSetupDirectory<TRes>
    implements CopyWith$Query$ServerSetupDirectory<TRes> {
  _CopyWithStubImpl$Query$ServerSetupDirectory(this._res);

  TRes _res;

  call({
    Query$ServerSetupDirectory$directory? directory,
    String? $__typename,
  }) => _res;

  CopyWith$Query$ServerSetupDirectory$directory<TRes> get directory =>
      CopyWith$Query$ServerSetupDirectory$directory.stub(_res);
}

const documentNodeQueryServerSetupDirectory = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'ServerSetupDirectory'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'path')),
          type: NamedTypeNode(
            name: NameNode(value: 'String'),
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
            name: NameNode(value: 'directory'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'path'),
                value: VariableNode(name: NameNode(value: 'path')),
              ),
            ],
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
                  name: NameNode(value: 'parent'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'directories'),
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
Query$ServerSetupDirectory _parserFn$Query$ServerSetupDirectory(
  Map<String, dynamic> data,
) => Query$ServerSetupDirectory.fromJson(data);
typedef OnQueryComplete$Query$ServerSetupDirectory = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$ServerSetupDirectory?,
);

class Options$Query$ServerSetupDirectory
    extends graphql.QueryOptions<Query$ServerSetupDirectory> {
  Options$Query$ServerSetupDirectory({
    String? operationName,
    Variables$Query$ServerSetupDirectory? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$ServerSetupDirectory? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$ServerSetupDirectory? onComplete,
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
                     : _parserFn$Query$ServerSetupDirectory(data),
               ),
         onError: onError,
         document: documentNodeQueryServerSetupDirectory,
         parserFn: _parserFn$Query$ServerSetupDirectory,
       );

  final OnQueryComplete$Query$ServerSetupDirectory? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$ServerSetupDirectory
    extends graphql.WatchQueryOptions<Query$ServerSetupDirectory> {
  WatchOptions$Query$ServerSetupDirectory({
    String? operationName,
    Variables$Query$ServerSetupDirectory? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$ServerSetupDirectory? typedOptimisticResult,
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
         document: documentNodeQueryServerSetupDirectory,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$ServerSetupDirectory,
       );
}

class FetchMoreOptions$Query$ServerSetupDirectory
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$ServerSetupDirectory({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$ServerSetupDirectory? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryServerSetupDirectory,
       );
}

extension ClientExtension$Query$ServerSetupDirectory on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$ServerSetupDirectory>>
  query$ServerSetupDirectory([
    Options$Query$ServerSetupDirectory? options,
  ]) async => await this.query(options ?? Options$Query$ServerSetupDirectory());

  graphql.ObservableQuery<Query$ServerSetupDirectory>
  watchQuery$ServerSetupDirectory([
    WatchOptions$Query$ServerSetupDirectory? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$ServerSetupDirectory());

  void writeQuery$ServerSetupDirectory({
    required Query$ServerSetupDirectory data,
    Variables$Query$ServerSetupDirectory? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(
        document: documentNodeQueryServerSetupDirectory,
      ),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$ServerSetupDirectory? readQuery$ServerSetupDirectory({
    Variables$Query$ServerSetupDirectory? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryServerSetupDirectory,
        ),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$ServerSetupDirectory.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$ServerSetupDirectory>
useQuery$ServerSetupDirectory([Options$Query$ServerSetupDirectory? options]) =>
    graphql_flutter.useQuery(options ?? Options$Query$ServerSetupDirectory());
graphql.ObservableQuery<Query$ServerSetupDirectory>
useWatchQuery$ServerSetupDirectory([
  WatchOptions$Query$ServerSetupDirectory? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$ServerSetupDirectory(),
);

class Query$ServerSetupDirectory$Widget
    extends graphql_flutter.Query<Query$ServerSetupDirectory> {
  Query$ServerSetupDirectory$Widget({
    widgets.Key? key,
    Options$Query$ServerSetupDirectory? options,
    required graphql_flutter.QueryBuilder<Query$ServerSetupDirectory> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$ServerSetupDirectory(),
         builder: builder,
       );
}

class Query$ServerSetupDirectory$directory {
  Query$ServerSetupDirectory$directory({
    required this.path,
    this.parent,
    required this.directories,
    this.$__typename = 'Directory',
  });

  factory Query$ServerSetupDirectory$directory.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$path = json['path'];
    final l$parent = json['parent'];
    final l$directories = json['directories'];
    final l$$__typename = json['__typename'];
    return Query$ServerSetupDirectory$directory(
      path: (l$path as String),
      parent: (l$parent as String?),
      directories: (l$directories as List<dynamic>)
          .map((e) => (e as String))
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final String path;

  final String? parent;

  final List<String> directories;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$path = path;
    _resultData['path'] = l$path;
    final l$parent = parent;
    _resultData['parent'] = l$parent;
    final l$directories = directories;
    _resultData['directories'] = l$directories.map((e) => e).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$path = path;
    final l$parent = parent;
    final l$directories = directories;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$path,
      l$parent,
      Object.hashAll(l$directories.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$ServerSetupDirectory$directory ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$path = path;
    final lOther$path = other.path;
    if (l$path != lOther$path) {
      return false;
    }
    final l$parent = parent;
    final lOther$parent = other.parent;
    if (l$parent != lOther$parent) {
      return false;
    }
    final l$directories = directories;
    final lOther$directories = other.directories;
    if (l$directories.length != lOther$directories.length) {
      return false;
    }
    for (int i = 0; i < l$directories.length; i++) {
      final l$directories$entry = l$directories[i];
      final lOther$directories$entry = lOther$directories[i];
      if (l$directories$entry != lOther$directories$entry) {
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

extension UtilityExtension$Query$ServerSetupDirectory$directory
    on Query$ServerSetupDirectory$directory {
  CopyWith$Query$ServerSetupDirectory$directory<
    Query$ServerSetupDirectory$directory
  >
  get copyWith => CopyWith$Query$ServerSetupDirectory$directory(this, (i) => i);
}

abstract class CopyWith$Query$ServerSetupDirectory$directory<TRes> {
  factory CopyWith$Query$ServerSetupDirectory$directory(
    Query$ServerSetupDirectory$directory instance,
    TRes Function(Query$ServerSetupDirectory$directory) then,
  ) = _CopyWithImpl$Query$ServerSetupDirectory$directory;

  factory CopyWith$Query$ServerSetupDirectory$directory.stub(TRes res) =
      _CopyWithStubImpl$Query$ServerSetupDirectory$directory;

  TRes call({
    String? path,
    String? parent,
    List<String>? directories,
    String? $__typename,
  });
}

class _CopyWithImpl$Query$ServerSetupDirectory$directory<TRes>
    implements CopyWith$Query$ServerSetupDirectory$directory<TRes> {
  _CopyWithImpl$Query$ServerSetupDirectory$directory(
    this._instance,
    this._then,
  );

  final Query$ServerSetupDirectory$directory _instance;

  final TRes Function(Query$ServerSetupDirectory$directory) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? path = _undefined,
    Object? parent = _undefined,
    Object? directories = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$ServerSetupDirectory$directory(
      path: path == _undefined || path == null
          ? _instance.path
          : (path as String),
      parent: parent == _undefined ? _instance.parent : (parent as String?),
      directories: directories == _undefined || directories == null
          ? _instance.directories
          : (directories as List<String>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$ServerSetupDirectory$directory<TRes>
    implements CopyWith$Query$ServerSetupDirectory$directory<TRes> {
  _CopyWithStubImpl$Query$ServerSetupDirectory$directory(this._res);

  TRes _res;

  call({
    String? path,
    String? parent,
    List<String>? directories,
    String? $__typename,
  }) => _res;
}

class Variables$Mutation$ServerSetup {
  factory Variables$Mutation$ServerSetup({required Input$SetupInput input}) =>
      Variables$Mutation$ServerSetup._({r'input': input});

  Variables$Mutation$ServerSetup._(this._$data);

  factory Variables$Mutation$ServerSetup.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$SetupInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$ServerSetup._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$SetupInput get input => (_$data['input'] as Input$SetupInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$ServerSetup<Variables$Mutation$ServerSetup>
  get copyWith => CopyWith$Variables$Mutation$ServerSetup(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$ServerSetup ||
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

abstract class CopyWith$Variables$Mutation$ServerSetup<TRes> {
  factory CopyWith$Variables$Mutation$ServerSetup(
    Variables$Mutation$ServerSetup instance,
    TRes Function(Variables$Mutation$ServerSetup) then,
  ) = _CopyWithImpl$Variables$Mutation$ServerSetup;

  factory CopyWith$Variables$Mutation$ServerSetup.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$ServerSetup;

  TRes call({Input$SetupInput? input});
}

class _CopyWithImpl$Variables$Mutation$ServerSetup<TRes>
    implements CopyWith$Variables$Mutation$ServerSetup<TRes> {
  _CopyWithImpl$Variables$Mutation$ServerSetup(this._instance, this._then);

  final Variables$Mutation$ServerSetup _instance;

  final TRes Function(Variables$Mutation$ServerSetup) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$ServerSetup._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$SetupInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$ServerSetup<TRes>
    implements CopyWith$Variables$Mutation$ServerSetup<TRes> {
  _CopyWithStubImpl$Variables$Mutation$ServerSetup(this._res);

  TRes _res;

  call({Input$SetupInput? input}) => _res;
}

class Mutation$ServerSetup {
  Mutation$ServerSetup({required this.setup, this.$__typename = 'Mutation'});

  factory Mutation$ServerSetup.fromJson(Map<String, dynamic> json) {
    final l$setup = json['setup'];
    final l$$__typename = json['__typename'];
    return Mutation$ServerSetup(
      setup: (l$setup as bool),
      $__typename: (l$$__typename as String),
    );
  }

  final bool setup;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$setup = setup;
    _resultData['setup'] = l$setup;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$setup = setup;
    final l$$__typename = $__typename;
    return Object.hashAll([l$setup, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$ServerSetup || runtimeType != other.runtimeType) {
      return false;
    }
    final l$setup = setup;
    final lOther$setup = other.setup;
    if (l$setup != lOther$setup) {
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

extension UtilityExtension$Mutation$ServerSetup on Mutation$ServerSetup {
  CopyWith$Mutation$ServerSetup<Mutation$ServerSetup> get copyWith =>
      CopyWith$Mutation$ServerSetup(this, (i) => i);
}

abstract class CopyWith$Mutation$ServerSetup<TRes> {
  factory CopyWith$Mutation$ServerSetup(
    Mutation$ServerSetup instance,
    TRes Function(Mutation$ServerSetup) then,
  ) = _CopyWithImpl$Mutation$ServerSetup;

  factory CopyWith$Mutation$ServerSetup.stub(TRes res) =
      _CopyWithStubImpl$Mutation$ServerSetup;

  TRes call({bool? setup, String? $__typename});
}

class _CopyWithImpl$Mutation$ServerSetup<TRes>
    implements CopyWith$Mutation$ServerSetup<TRes> {
  _CopyWithImpl$Mutation$ServerSetup(this._instance, this._then);

  final Mutation$ServerSetup _instance;

  final TRes Function(Mutation$ServerSetup) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? setup = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Mutation$ServerSetup(
          setup: setup == _undefined || setup == null
              ? _instance.setup
              : (setup as bool),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Mutation$ServerSetup<TRes>
    implements CopyWith$Mutation$ServerSetup<TRes> {
  _CopyWithStubImpl$Mutation$ServerSetup(this._res);

  TRes _res;

  call({bool? setup, String? $__typename}) => _res;
}

const documentNodeMutationServerSetup = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'ServerSetup'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'SetupInput'),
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
            name: NameNode(value: 'setup'),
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
Mutation$ServerSetup _parserFn$Mutation$ServerSetup(
  Map<String, dynamic> data,
) => Mutation$ServerSetup.fromJson(data);
typedef OnMutationCompleted$Mutation$ServerSetup = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$ServerSetup?,
);

class Options$Mutation$ServerSetup
    extends graphql.MutationOptions<Mutation$ServerSetup> {
  Options$Mutation$ServerSetup({
    String? operationName,
    required Variables$Mutation$ServerSetup variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$ServerSetup? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$ServerSetup? onCompleted,
    graphql.OnMutationUpdate<Mutation$ServerSetup>? update,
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
                 data == null ? null : _parserFn$Mutation$ServerSetup(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationServerSetup,
         parserFn: _parserFn$Mutation$ServerSetup,
       );

  final OnMutationCompleted$Mutation$ServerSetup? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$ServerSetup
    extends graphql.WatchQueryOptions<Mutation$ServerSetup> {
  WatchOptions$Mutation$ServerSetup({
    String? operationName,
    required Variables$Mutation$ServerSetup variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$ServerSetup? typedOptimisticResult,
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
         document: documentNodeMutationServerSetup,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$ServerSetup,
       );
}

extension ClientExtension$Mutation$ServerSetup on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$ServerSetup>> mutate$ServerSetup(
    Options$Mutation$ServerSetup options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$ServerSetup> watchMutation$ServerSetup(
    WatchOptions$Mutation$ServerSetup options,
  ) => this.watchMutation(options);
}

class Mutation$ServerSetup$HookResult {
  Mutation$ServerSetup$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$ServerSetup runMutation;

  final graphql.QueryResult<Mutation$ServerSetup> result;
}

Mutation$ServerSetup$HookResult useMutation$ServerSetup([
  WidgetOptions$Mutation$ServerSetup? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$ServerSetup(),
  );
  return Mutation$ServerSetup$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$ServerSetup> useWatchMutation$ServerSetup(
  WatchOptions$Mutation$ServerSetup options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$ServerSetup
    extends graphql.MutationOptions<Mutation$ServerSetup> {
  WidgetOptions$Mutation$ServerSetup({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$ServerSetup? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$ServerSetup? onCompleted,
    graphql.OnMutationUpdate<Mutation$ServerSetup>? update,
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
                 data == null ? null : _parserFn$Mutation$ServerSetup(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationServerSetup,
         parserFn: _parserFn$Mutation$ServerSetup,
       );

  final OnMutationCompleted$Mutation$ServerSetup? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$ServerSetup =
    graphql.MultiSourceResult<Mutation$ServerSetup> Function(
      Variables$Mutation$ServerSetup, {
      Object? optimisticResult,
      Mutation$ServerSetup? typedOptimisticResult,
    });
typedef Builder$Mutation$ServerSetup = widgets.Widget Function(
  RunMutation$Mutation$ServerSetup,
  graphql.QueryResult<Mutation$ServerSetup>?,
);

class Mutation$ServerSetup$Widget
    extends graphql_flutter.Mutation<Mutation$ServerSetup> {
  Mutation$ServerSetup$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$ServerSetup? options,
    required Builder$Mutation$ServerSetup builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$ServerSetup(),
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

class Variables$Mutation$ServerMigrate {
  factory Variables$Mutation$ServerMigrate({
    required Input$MigrateInput input,
  }) => Variables$Mutation$ServerMigrate._({r'input': input});

  Variables$Mutation$ServerMigrate._(this._$data);

  factory Variables$Mutation$ServerMigrate.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$MigrateInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$ServerMigrate._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$MigrateInput get input => (_$data['input'] as Input$MigrateInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$ServerMigrate<Variables$Mutation$ServerMigrate>
  get copyWith => CopyWith$Variables$Mutation$ServerMigrate(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$ServerMigrate ||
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

abstract class CopyWith$Variables$Mutation$ServerMigrate<TRes> {
  factory CopyWith$Variables$Mutation$ServerMigrate(
    Variables$Mutation$ServerMigrate instance,
    TRes Function(Variables$Mutation$ServerMigrate) then,
  ) = _CopyWithImpl$Variables$Mutation$ServerMigrate;

  factory CopyWith$Variables$Mutation$ServerMigrate.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$ServerMigrate;

  TRes call({Input$MigrateInput? input});
}

class _CopyWithImpl$Variables$Mutation$ServerMigrate<TRes>
    implements CopyWith$Variables$Mutation$ServerMigrate<TRes> {
  _CopyWithImpl$Variables$Mutation$ServerMigrate(this._instance, this._then);

  final Variables$Mutation$ServerMigrate _instance;

  final TRes Function(Variables$Mutation$ServerMigrate) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$ServerMigrate._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$MigrateInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$ServerMigrate<TRes>
    implements CopyWith$Variables$Mutation$ServerMigrate<TRes> {
  _CopyWithStubImpl$Variables$Mutation$ServerMigrate(this._res);

  TRes _res;

  call({Input$MigrateInput? input}) => _res;
}

class Mutation$ServerMigrate {
  Mutation$ServerMigrate({
    required this.migrate,
    this.$__typename = 'Mutation',
  });

  factory Mutation$ServerMigrate.fromJson(Map<String, dynamic> json) {
    final l$migrate = json['migrate'];
    final l$$__typename = json['__typename'];
    return Mutation$ServerMigrate(
      migrate: (l$migrate as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String migrate;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$migrate = migrate;
    _resultData['migrate'] = l$migrate;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$migrate = migrate;
    final l$$__typename = $__typename;
    return Object.hashAll([l$migrate, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$ServerMigrate || runtimeType != other.runtimeType) {
      return false;
    }
    final l$migrate = migrate;
    final lOther$migrate = other.migrate;
    if (l$migrate != lOther$migrate) {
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

extension UtilityExtension$Mutation$ServerMigrate on Mutation$ServerMigrate {
  CopyWith$Mutation$ServerMigrate<Mutation$ServerMigrate> get copyWith =>
      CopyWith$Mutation$ServerMigrate(this, (i) => i);
}

abstract class CopyWith$Mutation$ServerMigrate<TRes> {
  factory CopyWith$Mutation$ServerMigrate(
    Mutation$ServerMigrate instance,
    TRes Function(Mutation$ServerMigrate) then,
  ) = _CopyWithImpl$Mutation$ServerMigrate;

  factory CopyWith$Mutation$ServerMigrate.stub(TRes res) =
      _CopyWithStubImpl$Mutation$ServerMigrate;

  TRes call({String? migrate, String? $__typename});
}

class _CopyWithImpl$Mutation$ServerMigrate<TRes>
    implements CopyWith$Mutation$ServerMigrate<TRes> {
  _CopyWithImpl$Mutation$ServerMigrate(this._instance, this._then);

  final Mutation$ServerMigrate _instance;

  final TRes Function(Mutation$ServerMigrate) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? migrate = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Mutation$ServerMigrate(
          migrate: migrate == _undefined || migrate == null
              ? _instance.migrate
              : (migrate as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Mutation$ServerMigrate<TRes>
    implements CopyWith$Mutation$ServerMigrate<TRes> {
  _CopyWithStubImpl$Mutation$ServerMigrate(this._res);

  TRes _res;

  call({String? migrate, String? $__typename}) => _res;
}

const documentNodeMutationServerMigrate = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'ServerMigrate'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'MigrateInput'),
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
            name: NameNode(value: 'migrate'),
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
Mutation$ServerMigrate _parserFn$Mutation$ServerMigrate(
  Map<String, dynamic> data,
) => Mutation$ServerMigrate.fromJson(data);
typedef OnMutationCompleted$Mutation$ServerMigrate = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$ServerMigrate?,
);

class Options$Mutation$ServerMigrate
    extends graphql.MutationOptions<Mutation$ServerMigrate> {
  Options$Mutation$ServerMigrate({
    String? operationName,
    required Variables$Mutation$ServerMigrate variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$ServerMigrate? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$ServerMigrate? onCompleted,
    graphql.OnMutationUpdate<Mutation$ServerMigrate>? update,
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
                 data == null ? null : _parserFn$Mutation$ServerMigrate(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationServerMigrate,
         parserFn: _parserFn$Mutation$ServerMigrate,
       );

  final OnMutationCompleted$Mutation$ServerMigrate? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$ServerMigrate
    extends graphql.WatchQueryOptions<Mutation$ServerMigrate> {
  WatchOptions$Mutation$ServerMigrate({
    String? operationName,
    required Variables$Mutation$ServerMigrate variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$ServerMigrate? typedOptimisticResult,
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
         document: documentNodeMutationServerMigrate,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$ServerMigrate,
       );
}

extension ClientExtension$Mutation$ServerMigrate on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$ServerMigrate>> mutate$ServerMigrate(
    Options$Mutation$ServerMigrate options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$ServerMigrate> watchMutation$ServerMigrate(
    WatchOptions$Mutation$ServerMigrate options,
  ) => this.watchMutation(options);
}

class Mutation$ServerMigrate$HookResult {
  Mutation$ServerMigrate$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$ServerMigrate runMutation;

  final graphql.QueryResult<Mutation$ServerMigrate> result;
}

Mutation$ServerMigrate$HookResult useMutation$ServerMigrate([
  WidgetOptions$Mutation$ServerMigrate? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$ServerMigrate(),
  );
  return Mutation$ServerMigrate$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$ServerMigrate> useWatchMutation$ServerMigrate(
  WatchOptions$Mutation$ServerMigrate options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$ServerMigrate
    extends graphql.MutationOptions<Mutation$ServerMigrate> {
  WidgetOptions$Mutation$ServerMigrate({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$ServerMigrate? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$ServerMigrate? onCompleted,
    graphql.OnMutationUpdate<Mutation$ServerMigrate>? update,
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
                 data == null ? null : _parserFn$Mutation$ServerMigrate(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationServerMigrate,
         parserFn: _parserFn$Mutation$ServerMigrate,
       );

  final OnMutationCompleted$Mutation$ServerMigrate? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$ServerMigrate =
    graphql.MultiSourceResult<Mutation$ServerMigrate> Function(
      Variables$Mutation$ServerMigrate, {
      Object? optimisticResult,
      Mutation$ServerMigrate? typedOptimisticResult,
    });
typedef Builder$Mutation$ServerMigrate = widgets.Widget Function(
  RunMutation$Mutation$ServerMigrate,
  graphql.QueryResult<Mutation$ServerMigrate>?,
);

class Mutation$ServerMigrate$Widget
    extends graphql_flutter.Mutation<Mutation$ServerMigrate> {
  Mutation$ServerMigrate$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$ServerMigrate? options,
    required Builder$Mutation$ServerMigrate builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$ServerMigrate(),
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

class Mutation$ServerDownloadFFMpeg {
  Mutation$ServerDownloadFFMpeg({
    required this.downloadFFMpeg,
    this.$__typename = 'Mutation',
  });

  factory Mutation$ServerDownloadFFMpeg.fromJson(Map<String, dynamic> json) {
    final l$downloadFFMpeg = json['downloadFFMpeg'];
    final l$$__typename = json['__typename'];
    return Mutation$ServerDownloadFFMpeg(
      downloadFFMpeg: (l$downloadFFMpeg as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String downloadFFMpeg;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$downloadFFMpeg = downloadFFMpeg;
    _resultData['downloadFFMpeg'] = l$downloadFFMpeg;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$downloadFFMpeg = downloadFFMpeg;
    final l$$__typename = $__typename;
    return Object.hashAll([l$downloadFFMpeg, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$ServerDownloadFFMpeg ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$downloadFFMpeg = downloadFFMpeg;
    final lOther$downloadFFMpeg = other.downloadFFMpeg;
    if (l$downloadFFMpeg != lOther$downloadFFMpeg) {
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

extension UtilityExtension$Mutation$ServerDownloadFFMpeg
    on Mutation$ServerDownloadFFMpeg {
  CopyWith$Mutation$ServerDownloadFFMpeg<Mutation$ServerDownloadFFMpeg>
  get copyWith => CopyWith$Mutation$ServerDownloadFFMpeg(this, (i) => i);
}

abstract class CopyWith$Mutation$ServerDownloadFFMpeg<TRes> {
  factory CopyWith$Mutation$ServerDownloadFFMpeg(
    Mutation$ServerDownloadFFMpeg instance,
    TRes Function(Mutation$ServerDownloadFFMpeg) then,
  ) = _CopyWithImpl$Mutation$ServerDownloadFFMpeg;

  factory CopyWith$Mutation$ServerDownloadFFMpeg.stub(TRes res) =
      _CopyWithStubImpl$Mutation$ServerDownloadFFMpeg;

  TRes call({String? downloadFFMpeg, String? $__typename});
}

class _CopyWithImpl$Mutation$ServerDownloadFFMpeg<TRes>
    implements CopyWith$Mutation$ServerDownloadFFMpeg<TRes> {
  _CopyWithImpl$Mutation$ServerDownloadFFMpeg(this._instance, this._then);

  final Mutation$ServerDownloadFFMpeg _instance;

  final TRes Function(Mutation$ServerDownloadFFMpeg) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? downloadFFMpeg = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$ServerDownloadFFMpeg(
      downloadFFMpeg: downloadFFMpeg == _undefined || downloadFFMpeg == null
          ? _instance.downloadFFMpeg
          : (downloadFFMpeg as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Mutation$ServerDownloadFFMpeg<TRes>
    implements CopyWith$Mutation$ServerDownloadFFMpeg<TRes> {
  _CopyWithStubImpl$Mutation$ServerDownloadFFMpeg(this._res);

  TRes _res;

  call({String? downloadFFMpeg, String? $__typename}) => _res;
}

const documentNodeMutationServerDownloadFFMpeg = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'ServerDownloadFFMpeg'),
      variableDefinitions: [],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'downloadFFMpeg'),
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
  ],
);
Mutation$ServerDownloadFFMpeg _parserFn$Mutation$ServerDownloadFFMpeg(
  Map<String, dynamic> data,
) => Mutation$ServerDownloadFFMpeg.fromJson(data);
typedef OnMutationCompleted$Mutation$ServerDownloadFFMpeg =
    FutureOr<void> Function(
      Map<String, dynamic>?,
      Mutation$ServerDownloadFFMpeg?,
    );

class Options$Mutation$ServerDownloadFFMpeg
    extends graphql.MutationOptions<Mutation$ServerDownloadFFMpeg> {
  Options$Mutation$ServerDownloadFFMpeg({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$ServerDownloadFFMpeg? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$ServerDownloadFFMpeg? onCompleted,
    graphql.OnMutationUpdate<Mutation$ServerDownloadFFMpeg>? update,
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
                     : _parserFn$Mutation$ServerDownloadFFMpeg(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationServerDownloadFFMpeg,
         parserFn: _parserFn$Mutation$ServerDownloadFFMpeg,
       );

  final OnMutationCompleted$Mutation$ServerDownloadFFMpeg?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$ServerDownloadFFMpeg
    extends graphql.WatchQueryOptions<Mutation$ServerDownloadFFMpeg> {
  WatchOptions$Mutation$ServerDownloadFFMpeg({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$ServerDownloadFFMpeg? typedOptimisticResult,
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
         document: documentNodeMutationServerDownloadFFMpeg,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$ServerDownloadFFMpeg,
       );
}

extension ClientExtension$Mutation$ServerDownloadFFMpeg
    on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$ServerDownloadFFMpeg>>
  mutate$ServerDownloadFFMpeg([
    Options$Mutation$ServerDownloadFFMpeg? options,
  ]) async =>
      await this.mutate(options ?? Options$Mutation$ServerDownloadFFMpeg());

  graphql.ObservableQuery<Mutation$ServerDownloadFFMpeg>
  watchMutation$ServerDownloadFFMpeg([
    WatchOptions$Mutation$ServerDownloadFFMpeg? options,
  ]) => this.watchMutation(
    options ?? WatchOptions$Mutation$ServerDownloadFFMpeg(),
  );
}

class Mutation$ServerDownloadFFMpeg$HookResult {
  Mutation$ServerDownloadFFMpeg$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$ServerDownloadFFMpeg runMutation;

  final graphql.QueryResult<Mutation$ServerDownloadFFMpeg> result;
}

Mutation$ServerDownloadFFMpeg$HookResult useMutation$ServerDownloadFFMpeg([
  WidgetOptions$Mutation$ServerDownloadFFMpeg? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$ServerDownloadFFMpeg(),
  );
  return Mutation$ServerDownloadFFMpeg$HookResult(
    ({optimisticResult, typedOptimisticResult}) => result.runMutation(
      const {},
      optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
    ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$ServerDownloadFFMpeg>
useWatchMutation$ServerDownloadFFMpeg([
  WatchOptions$Mutation$ServerDownloadFFMpeg? options,
]) => graphql_flutter.useWatchMutation(
  options ?? WatchOptions$Mutation$ServerDownloadFFMpeg(),
);

class WidgetOptions$Mutation$ServerDownloadFFMpeg
    extends graphql.MutationOptions<Mutation$ServerDownloadFFMpeg> {
  WidgetOptions$Mutation$ServerDownloadFFMpeg({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$ServerDownloadFFMpeg? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$ServerDownloadFFMpeg? onCompleted,
    graphql.OnMutationUpdate<Mutation$ServerDownloadFFMpeg>? update,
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
                     : _parserFn$Mutation$ServerDownloadFFMpeg(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationServerDownloadFFMpeg,
         parserFn: _parserFn$Mutation$ServerDownloadFFMpeg,
       );

  final OnMutationCompleted$Mutation$ServerDownloadFFMpeg?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$ServerDownloadFFMpeg =
    graphql.MultiSourceResult<Mutation$ServerDownloadFFMpeg> Function({
      Object? optimisticResult,
      Mutation$ServerDownloadFFMpeg? typedOptimisticResult,
    });
typedef Builder$Mutation$ServerDownloadFFMpeg = widgets.Widget Function(
  RunMutation$Mutation$ServerDownloadFFMpeg,
  graphql.QueryResult<Mutation$ServerDownloadFFMpeg>?,
);

class Mutation$ServerDownloadFFMpeg$Widget
    extends graphql_flutter.Mutation<Mutation$ServerDownloadFFMpeg> {
  Mutation$ServerDownloadFFMpeg$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$ServerDownloadFFMpeg? options,
    required Builder$Mutation$ServerDownloadFFMpeg builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$ServerDownloadFFMpeg(),
         builder: (run, result) => builder(
           ({optimisticResult, typedOptimisticResult}) => run(
             const {},
             optimisticResult:
                 optimisticResult ?? typedOptimisticResult?.toJson(),
           ),
           result,
         ),
       );
}

class Variables$Query$ServerSetupFindJob {
  factory Variables$Query$ServerSetupFindJob({required String id}) =>
      Variables$Query$ServerSetupFindJob._({r'id': id});

  Variables$Query$ServerSetupFindJob._(this._$data);

  factory Variables$Query$ServerSetupFindJob.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    return Variables$Query$ServerSetupFindJob._(result$data);
  }

  Map<String, dynamic> _$data;

  String get id => (_$data['id'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = l$id;
    return result$data;
  }

  CopyWith$Variables$Query$ServerSetupFindJob<
    Variables$Query$ServerSetupFindJob
  >
  get copyWith => CopyWith$Variables$Query$ServerSetupFindJob(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$ServerSetupFindJob ||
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

abstract class CopyWith$Variables$Query$ServerSetupFindJob<TRes> {
  factory CopyWith$Variables$Query$ServerSetupFindJob(
    Variables$Query$ServerSetupFindJob instance,
    TRes Function(Variables$Query$ServerSetupFindJob) then,
  ) = _CopyWithImpl$Variables$Query$ServerSetupFindJob;

  factory CopyWith$Variables$Query$ServerSetupFindJob.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$ServerSetupFindJob;

  TRes call({String? id});
}

class _CopyWithImpl$Variables$Query$ServerSetupFindJob<TRes>
    implements CopyWith$Variables$Query$ServerSetupFindJob<TRes> {
  _CopyWithImpl$Variables$Query$ServerSetupFindJob(this._instance, this._then);

  final Variables$Query$ServerSetupFindJob _instance;

  final TRes Function(Variables$Query$ServerSetupFindJob) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined}) => _then(
    Variables$Query$ServerSetupFindJob._({
      ..._instance._$data,
      if (id != _undefined && id != null) 'id': (id as String),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$ServerSetupFindJob<TRes>
    implements CopyWith$Variables$Query$ServerSetupFindJob<TRes> {
  _CopyWithStubImpl$Variables$Query$ServerSetupFindJob(this._res);

  TRes _res;

  call({String? id}) => _res;
}

class Query$ServerSetupFindJob {
  Query$ServerSetupFindJob({this.findJob, this.$__typename = 'Query'});

  factory Query$ServerSetupFindJob.fromJson(Map<String, dynamic> json) {
    final l$findJob = json['findJob'];
    final l$$__typename = json['__typename'];
    return Query$ServerSetupFindJob(
      findJob: l$findJob == null
          ? null
          : Query$ServerSetupFindJob$findJob.fromJson(
              (l$findJob as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$ServerSetupFindJob$findJob? findJob;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findJob = findJob;
    _resultData['findJob'] = l$findJob?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findJob = findJob;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findJob, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$ServerSetupFindJob ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$findJob = findJob;
    final lOther$findJob = other.findJob;
    if (l$findJob != lOther$findJob) {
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

extension UtilityExtension$Query$ServerSetupFindJob
    on Query$ServerSetupFindJob {
  CopyWith$Query$ServerSetupFindJob<Query$ServerSetupFindJob> get copyWith =>
      CopyWith$Query$ServerSetupFindJob(this, (i) => i);
}

abstract class CopyWith$Query$ServerSetupFindJob<TRes> {
  factory CopyWith$Query$ServerSetupFindJob(
    Query$ServerSetupFindJob instance,
    TRes Function(Query$ServerSetupFindJob) then,
  ) = _CopyWithImpl$Query$ServerSetupFindJob;

  factory CopyWith$Query$ServerSetupFindJob.stub(TRes res) =
      _CopyWithStubImpl$Query$ServerSetupFindJob;

  TRes call({Query$ServerSetupFindJob$findJob? findJob, String? $__typename});
  CopyWith$Query$ServerSetupFindJob$findJob<TRes> get findJob;
}

class _CopyWithImpl$Query$ServerSetupFindJob<TRes>
    implements CopyWith$Query$ServerSetupFindJob<TRes> {
  _CopyWithImpl$Query$ServerSetupFindJob(this._instance, this._then);

  final Query$ServerSetupFindJob _instance;

  final TRes Function(Query$ServerSetupFindJob) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? findJob = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$ServerSetupFindJob(
          findJob: findJob == _undefined
              ? _instance.findJob
              : (findJob as Query$ServerSetupFindJob$findJob?),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );

  CopyWith$Query$ServerSetupFindJob$findJob<TRes> get findJob {
    final local$findJob = _instance.findJob;
    return local$findJob == null
        ? CopyWith$Query$ServerSetupFindJob$findJob.stub(_then(_instance))
        : CopyWith$Query$ServerSetupFindJob$findJob(
            local$findJob,
            (e) => call(findJob: e),
          );
  }
}

class _CopyWithStubImpl$Query$ServerSetupFindJob<TRes>
    implements CopyWith$Query$ServerSetupFindJob<TRes> {
  _CopyWithStubImpl$Query$ServerSetupFindJob(this._res);

  TRes _res;

  call({Query$ServerSetupFindJob$findJob? findJob, String? $__typename}) =>
      _res;

  CopyWith$Query$ServerSetupFindJob$findJob<TRes> get findJob =>
      CopyWith$Query$ServerSetupFindJob$findJob.stub(_res);
}

const documentNodeQueryServerSetupFindJob = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'ServerSetupFindJob'),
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
            name: NameNode(value: 'findJob'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'input'),
                value: ObjectValueNode(
                  fields: [
                    ObjectFieldNode(
                      name: NameNode(value: 'id'),
                      value: VariableNode(name: NameNode(value: 'id')),
                    ),
                  ],
                ),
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
                  name: NameNode(value: 'status'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'subTasks'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'description'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'progress'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'error'),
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
Query$ServerSetupFindJob _parserFn$Query$ServerSetupFindJob(
  Map<String, dynamic> data,
) => Query$ServerSetupFindJob.fromJson(data);
typedef OnQueryComplete$Query$ServerSetupFindJob = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$ServerSetupFindJob?,
);

class Options$Query$ServerSetupFindJob
    extends graphql.QueryOptions<Query$ServerSetupFindJob> {
  Options$Query$ServerSetupFindJob({
    String? operationName,
    required Variables$Query$ServerSetupFindJob variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$ServerSetupFindJob? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$ServerSetupFindJob? onComplete,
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
                 data == null ? null : _parserFn$Query$ServerSetupFindJob(data),
               ),
         onError: onError,
         document: documentNodeQueryServerSetupFindJob,
         parserFn: _parserFn$Query$ServerSetupFindJob,
       );

  final OnQueryComplete$Query$ServerSetupFindJob? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$ServerSetupFindJob
    extends graphql.WatchQueryOptions<Query$ServerSetupFindJob> {
  WatchOptions$Query$ServerSetupFindJob({
    String? operationName,
    required Variables$Query$ServerSetupFindJob variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$ServerSetupFindJob? typedOptimisticResult,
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
         document: documentNodeQueryServerSetupFindJob,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$ServerSetupFindJob,
       );
}

class FetchMoreOptions$Query$ServerSetupFindJob
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$ServerSetupFindJob({
    required graphql.UpdateQuery updateQuery,
    required Variables$Query$ServerSetupFindJob variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables.toJson(),
         document: documentNodeQueryServerSetupFindJob,
       );
}

extension ClientExtension$Query$ServerSetupFindJob on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$ServerSetupFindJob>>
  query$ServerSetupFindJob(Options$Query$ServerSetupFindJob options) async =>
      await this.query(options);

  graphql.ObservableQuery<Query$ServerSetupFindJob>
  watchQuery$ServerSetupFindJob(
    WatchOptions$Query$ServerSetupFindJob options,
  ) => this.watchQuery(options);

  void writeQuery$ServerSetupFindJob({
    required Query$ServerSetupFindJob data,
    required Variables$Query$ServerSetupFindJob variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(
        document: documentNodeQueryServerSetupFindJob,
      ),
      variables: variables.toJson(),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$ServerSetupFindJob? readQuery$ServerSetupFindJob({
    required Variables$Query$ServerSetupFindJob variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryServerSetupFindJob,
        ),
        variables: variables.toJson(),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$ServerSetupFindJob.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$ServerSetupFindJob>
useQuery$ServerSetupFindJob(Options$Query$ServerSetupFindJob options) =>
    graphql_flutter.useQuery(options);
graphql.ObservableQuery<Query$ServerSetupFindJob>
useWatchQuery$ServerSetupFindJob(
  WatchOptions$Query$ServerSetupFindJob options,
) => graphql_flutter.useWatchQuery(options);

class Query$ServerSetupFindJob$Widget
    extends graphql_flutter.Query<Query$ServerSetupFindJob> {
  Query$ServerSetupFindJob$Widget({
    widgets.Key? key,
    required Options$Query$ServerSetupFindJob options,
    required graphql_flutter.QueryBuilder<Query$ServerSetupFindJob> builder,
  }) : super(key: key, options: options, builder: builder);
}

class Query$ServerSetupFindJob$findJob {
  Query$ServerSetupFindJob$findJob({
    required this.id,
    required this.status,
    this.subTasks,
    required this.description,
    this.progress,
    this.error,
    this.$__typename = 'Job',
  });

  factory Query$ServerSetupFindJob$findJob.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$status = json['status'];
    final l$subTasks = json['subTasks'];
    final l$description = json['description'];
    final l$progress = json['progress'];
    final l$error = json['error'];
    final l$$__typename = json['__typename'];
    return Query$ServerSetupFindJob$findJob(
      id: (l$id as String),
      status: fromJson$Enum$JobStatus((l$status as String)),
      subTasks: (l$subTasks as List<dynamic>?)
          ?.map((e) => (e as String))
          .toList(),
      description: (l$description as String),
      progress: (l$progress as num?)?.toDouble(),
      error: (l$error as String?),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final Enum$JobStatus status;

  final List<String>? subTasks;

  final String description;

  final double? progress;

  final String? error;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$status = status;
    _resultData['status'] = toJson$Enum$JobStatus(l$status);
    final l$subTasks = subTasks;
    _resultData['subTasks'] = l$subTasks?.map((e) => e).toList();
    final l$description = description;
    _resultData['description'] = l$description;
    final l$progress = progress;
    _resultData['progress'] = l$progress;
    final l$error = error;
    _resultData['error'] = l$error;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$status = status;
    final l$subTasks = subTasks;
    final l$description = description;
    final l$progress = progress;
    final l$error = error;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$status,
      l$subTasks == null ? null : Object.hashAll(l$subTasks.map((v) => v)),
      l$description,
      l$progress,
      l$error,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$ServerSetupFindJob$findJob ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$status = status;
    final lOther$status = other.status;
    if (l$status != lOther$status) {
      return false;
    }
    final l$subTasks = subTasks;
    final lOther$subTasks = other.subTasks;
    if (l$subTasks != null && lOther$subTasks != null) {
      if (l$subTasks.length != lOther$subTasks.length) {
        return false;
      }
      for (int i = 0; i < l$subTasks.length; i++) {
        final l$subTasks$entry = l$subTasks[i];
        final lOther$subTasks$entry = lOther$subTasks[i];
        if (l$subTasks$entry != lOther$subTasks$entry) {
          return false;
        }
      }
    } else if (l$subTasks != lOther$subTasks) {
      return false;
    }
    final l$description = description;
    final lOther$description = other.description;
    if (l$description != lOther$description) {
      return false;
    }
    final l$progress = progress;
    final lOther$progress = other.progress;
    if (l$progress != lOther$progress) {
      return false;
    }
    final l$error = error;
    final lOther$error = other.error;
    if (l$error != lOther$error) {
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

extension UtilityExtension$Query$ServerSetupFindJob$findJob
    on Query$ServerSetupFindJob$findJob {
  CopyWith$Query$ServerSetupFindJob$findJob<Query$ServerSetupFindJob$findJob>
  get copyWith => CopyWith$Query$ServerSetupFindJob$findJob(this, (i) => i);
}

abstract class CopyWith$Query$ServerSetupFindJob$findJob<TRes> {
  factory CopyWith$Query$ServerSetupFindJob$findJob(
    Query$ServerSetupFindJob$findJob instance,
    TRes Function(Query$ServerSetupFindJob$findJob) then,
  ) = _CopyWithImpl$Query$ServerSetupFindJob$findJob;

  factory CopyWith$Query$ServerSetupFindJob$findJob.stub(TRes res) =
      _CopyWithStubImpl$Query$ServerSetupFindJob$findJob;

  TRes call({
    String? id,
    Enum$JobStatus? status,
    List<String>? subTasks,
    String? description,
    double? progress,
    String? error,
    String? $__typename,
  });
}

class _CopyWithImpl$Query$ServerSetupFindJob$findJob<TRes>
    implements CopyWith$Query$ServerSetupFindJob$findJob<TRes> {
  _CopyWithImpl$Query$ServerSetupFindJob$findJob(this._instance, this._then);

  final Query$ServerSetupFindJob$findJob _instance;

  final TRes Function(Query$ServerSetupFindJob$findJob) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? status = _undefined,
    Object? subTasks = _undefined,
    Object? description = _undefined,
    Object? progress = _undefined,
    Object? error = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$ServerSetupFindJob$findJob(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      status: status == _undefined || status == null
          ? _instance.status
          : (status as Enum$JobStatus),
      subTasks: subTasks == _undefined
          ? _instance.subTasks
          : (subTasks as List<String>?),
      description: description == _undefined || description == null
          ? _instance.description
          : (description as String),
      progress: progress == _undefined
          ? _instance.progress
          : (progress as double?),
      error: error == _undefined ? _instance.error : (error as String?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$ServerSetupFindJob$findJob<TRes>
    implements CopyWith$Query$ServerSetupFindJob$findJob<TRes> {
  _CopyWithStubImpl$Query$ServerSetupFindJob$findJob(this._res);

  TRes _res;

  call({
    String? id,
    Enum$JobStatus? status,
    List<String>? subTasks,
    String? description,
    double? progress,
    String? error,
    String? $__typename,
  }) => _res;
}
