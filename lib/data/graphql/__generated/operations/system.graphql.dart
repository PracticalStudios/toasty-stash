import '../schema/types/config.graphql.dart';
import '../schema/types/metadata.graphql.dart';

import 'dart:async';

import 'package:champ/data/graphql/scalars.dart';
import 'package:flutter/widgets.dart' as widgets;
import 'package:gql/ast.dart';
import 'package:graphql/client.dart' as graphql;
import 'package:graphql_flutter/graphql_flutter.dart' as graphql_flutter;

class Query$Version {
  Query$Version({required this.version, this.$__typename = 'Query'});

  factory Query$Version.fromJson(Map<String, dynamic> json) {
    final l$version = json['version'];
    final l$$__typename = json['__typename'];
    return Query$Version(
      version: Query$Version$version.fromJson(
        (l$version as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$Version$version version;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$version = version;
    _resultData['version'] = l$version.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$version = version;
    final l$$__typename = $__typename;
    return Object.hashAll([l$version, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$Version || runtimeType != other.runtimeType) {
      return false;
    }
    final l$version = version;
    final lOther$version = other.version;
    if (l$version != lOther$version) {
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

extension UtilityExtension$Query$Version on Query$Version {
  CopyWith$Query$Version<Query$Version> get copyWith =>
      CopyWith$Query$Version(this, (i) => i);
}

abstract class CopyWith$Query$Version<TRes> {
  factory CopyWith$Query$Version(
    Query$Version instance,
    TRes Function(Query$Version) then,
  ) = _CopyWithImpl$Query$Version;

  factory CopyWith$Query$Version.stub(TRes res) =
      _CopyWithStubImpl$Query$Version;

  TRes call({Query$Version$version? version, String? $__typename});
  CopyWith$Query$Version$version<TRes> get version;
}

class _CopyWithImpl$Query$Version<TRes>
    implements CopyWith$Query$Version<TRes> {
  _CopyWithImpl$Query$Version(this._instance, this._then);

  final Query$Version _instance;

  final TRes Function(Query$Version) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? version = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$Version(
          version: version == _undefined || version == null
              ? _instance.version
              : (version as Query$Version$version),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );

  CopyWith$Query$Version$version<TRes> get version {
    final local$version = _instance.version;
    return CopyWith$Query$Version$version(
      local$version,
      (e) => call(version: e),
    );
  }
}

class _CopyWithStubImpl$Query$Version<TRes>
    implements CopyWith$Query$Version<TRes> {
  _CopyWithStubImpl$Query$Version(this._res);

  TRes _res;

  call({Query$Version$version? version, String? $__typename}) => _res;

  CopyWith$Query$Version$version<TRes> get version =>
      CopyWith$Query$Version$version.stub(_res);
}

const documentNodeQueryVersion = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'Version'),
      variableDefinitions: [],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'version'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'version'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'hash'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'build_time'),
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
Query$Version _parserFn$Query$Version(Map<String, dynamic> data) =>
    Query$Version.fromJson(data);
typedef OnQueryComplete$Query$Version = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$Version?,
);

class Options$Query$Version extends graphql.QueryOptions<Query$Version> {
  Options$Query$Version({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$Version? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$Version? onComplete,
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
                 data == null ? null : _parserFn$Query$Version(data),
               ),
         onError: onError,
         document: documentNodeQueryVersion,
         parserFn: _parserFn$Query$Version,
       );

  final OnQueryComplete$Query$Version? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$Version
    extends graphql.WatchQueryOptions<Query$Version> {
  WatchOptions$Query$Version({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$Version? typedOptimisticResult,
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
         document: documentNodeQueryVersion,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$Version,
       );
}

class FetchMoreOptions$Query$Version extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$Version({required graphql.UpdateQuery updateQuery})
    : super(updateQuery: updateQuery, document: documentNodeQueryVersion);
}

extension ClientExtension$Query$Version on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$Version>> query$Version([
    Options$Query$Version? options,
  ]) async => await this.query(options ?? Options$Query$Version());

  graphql.ObservableQuery<Query$Version> watchQuery$Version([
    WatchOptions$Query$Version? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$Version());

  void writeQuery$Version({
    required Query$Version data,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryVersion),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$Version? readQuery$Version({bool optimistic = true}) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryVersion),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$Version.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$Version> useQuery$Version([
  Options$Query$Version? options,
]) => graphql_flutter.useQuery(options ?? Options$Query$Version());
graphql.ObservableQuery<Query$Version> useWatchQuery$Version([
  WatchOptions$Query$Version? options,
]) => graphql_flutter.useWatchQuery(options ?? WatchOptions$Query$Version());

class Query$Version$Widget extends graphql_flutter.Query<Query$Version> {
  Query$Version$Widget({
    widgets.Key? key,
    Options$Query$Version? options,
    required graphql_flutter.QueryBuilder<Query$Version> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$Version(),
         builder: builder,
       );
}

class Query$Version$version {
  Query$Version$version({
    this.version,
    required this.hash,
    required this.build_time,
    this.$__typename = 'Version',
  });

  factory Query$Version$version.fromJson(Map<String, dynamic> json) {
    final l$version = json['version'];
    final l$hash = json['hash'];
    final l$build_time = json['build_time'];
    final l$$__typename = json['__typename'];
    return Query$Version$version(
      version: (l$version as String?),
      hash: (l$hash as String),
      build_time: (l$build_time as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String? version;

  final String hash;

  final String build_time;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$version = version;
    _resultData['version'] = l$version;
    final l$hash = hash;
    _resultData['hash'] = l$hash;
    final l$build_time = build_time;
    _resultData['build_time'] = l$build_time;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$version = version;
    final l$hash = hash;
    final l$build_time = build_time;
    final l$$__typename = $__typename;
    return Object.hashAll([l$version, l$hash, l$build_time, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$Version$version || runtimeType != other.runtimeType) {
      return false;
    }
    final l$version = version;
    final lOther$version = other.version;
    if (l$version != lOther$version) {
      return false;
    }
    final l$hash = hash;
    final lOther$hash = other.hash;
    if (l$hash != lOther$hash) {
      return false;
    }
    final l$build_time = build_time;
    final lOther$build_time = other.build_time;
    if (l$build_time != lOther$build_time) {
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

extension UtilityExtension$Query$Version$version on Query$Version$version {
  CopyWith$Query$Version$version<Query$Version$version> get copyWith =>
      CopyWith$Query$Version$version(this, (i) => i);
}

abstract class CopyWith$Query$Version$version<TRes> {
  factory CopyWith$Query$Version$version(
    Query$Version$version instance,
    TRes Function(Query$Version$version) then,
  ) = _CopyWithImpl$Query$Version$version;

  factory CopyWith$Query$Version$version.stub(TRes res) =
      _CopyWithStubImpl$Query$Version$version;

  TRes call({
    String? version,
    String? hash,
    String? build_time,
    String? $__typename,
  });
}

class _CopyWithImpl$Query$Version$version<TRes>
    implements CopyWith$Query$Version$version<TRes> {
  _CopyWithImpl$Query$Version$version(this._instance, this._then);

  final Query$Version$version _instance;

  final TRes Function(Query$Version$version) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? version = _undefined,
    Object? hash = _undefined,
    Object? build_time = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$Version$version(
      version: version == _undefined ? _instance.version : (version as String?),
      hash: hash == _undefined || hash == null
          ? _instance.hash
          : (hash as String),
      build_time: build_time == _undefined || build_time == null
          ? _instance.build_time
          : (build_time as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$Version$version<TRes>
    implements CopyWith$Query$Version$version<TRes> {
  _CopyWithStubImpl$Query$Version$version(this._res);

  TRes _res;

  call({
    String? version,
    String? hash,
    String? build_time,
    String? $__typename,
  }) => _res;
}

class Query$SystemStatus {
  Query$SystemStatus({required this.systemStatus, this.$__typename = 'Query'});

  factory Query$SystemStatus.fromJson(Map<String, dynamic> json) {
    final l$systemStatus = json['systemStatus'];
    final l$$__typename = json['__typename'];
    return Query$SystemStatus(
      systemStatus: Query$SystemStatus$systemStatus.fromJson(
        (l$systemStatus as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$SystemStatus$systemStatus systemStatus;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$systemStatus = systemStatus;
    _resultData['systemStatus'] = l$systemStatus.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$systemStatus = systemStatus;
    final l$$__typename = $__typename;
    return Object.hashAll([l$systemStatus, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$SystemStatus || runtimeType != other.runtimeType) {
      return false;
    }
    final l$systemStatus = systemStatus;
    final lOther$systemStatus = other.systemStatus;
    if (l$systemStatus != lOther$systemStatus) {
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

extension UtilityExtension$Query$SystemStatus on Query$SystemStatus {
  CopyWith$Query$SystemStatus<Query$SystemStatus> get copyWith =>
      CopyWith$Query$SystemStatus(this, (i) => i);
}

abstract class CopyWith$Query$SystemStatus<TRes> {
  factory CopyWith$Query$SystemStatus(
    Query$SystemStatus instance,
    TRes Function(Query$SystemStatus) then,
  ) = _CopyWithImpl$Query$SystemStatus;

  factory CopyWith$Query$SystemStatus.stub(TRes res) =
      _CopyWithStubImpl$Query$SystemStatus;

  TRes call({
    Query$SystemStatus$systemStatus? systemStatus,
    String? $__typename,
  });
  CopyWith$Query$SystemStatus$systemStatus<TRes> get systemStatus;
}

class _CopyWithImpl$Query$SystemStatus<TRes>
    implements CopyWith$Query$SystemStatus<TRes> {
  _CopyWithImpl$Query$SystemStatus(this._instance, this._then);

  final Query$SystemStatus _instance;

  final TRes Function(Query$SystemStatus) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? systemStatus = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$SystemStatus(
      systemStatus: systemStatus == _undefined || systemStatus == null
          ? _instance.systemStatus
          : (systemStatus as Query$SystemStatus$systemStatus),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$SystemStatus$systemStatus<TRes> get systemStatus {
    final local$systemStatus = _instance.systemStatus;
    return CopyWith$Query$SystemStatus$systemStatus(
      local$systemStatus,
      (e) => call(systemStatus: e),
    );
  }
}

class _CopyWithStubImpl$Query$SystemStatus<TRes>
    implements CopyWith$Query$SystemStatus<TRes> {
  _CopyWithStubImpl$Query$SystemStatus(this._res);

  TRes _res;

  call({Query$SystemStatus$systemStatus? systemStatus, String? $__typename}) =>
      _res;

  CopyWith$Query$SystemStatus$systemStatus<TRes> get systemStatus =>
      CopyWith$Query$SystemStatus$systemStatus.stub(_res);
}

const documentNodeQuerySystemStatus = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'SystemStatus'),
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
                  name: NameNode(value: 'os'),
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
Query$SystemStatus _parserFn$Query$SystemStatus(Map<String, dynamic> data) =>
    Query$SystemStatus.fromJson(data);
typedef OnQueryComplete$Query$SystemStatus = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$SystemStatus?,
);

class Options$Query$SystemStatus
    extends graphql.QueryOptions<Query$SystemStatus> {
  Options$Query$SystemStatus({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$SystemStatus? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$SystemStatus? onComplete,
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
                 data == null ? null : _parserFn$Query$SystemStatus(data),
               ),
         onError: onError,
         document: documentNodeQuerySystemStatus,
         parserFn: _parserFn$Query$SystemStatus,
       );

  final OnQueryComplete$Query$SystemStatus? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$SystemStatus
    extends graphql.WatchQueryOptions<Query$SystemStatus> {
  WatchOptions$Query$SystemStatus({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$SystemStatus? typedOptimisticResult,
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
         document: documentNodeQuerySystemStatus,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$SystemStatus,
       );
}

class FetchMoreOptions$Query$SystemStatus extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$SystemStatus({
    required graphql.UpdateQuery updateQuery,
  }) : super(updateQuery: updateQuery, document: documentNodeQuerySystemStatus);
}

extension ClientExtension$Query$SystemStatus on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$SystemStatus>> query$SystemStatus([
    Options$Query$SystemStatus? options,
  ]) async => await this.query(options ?? Options$Query$SystemStatus());

  graphql.ObservableQuery<Query$SystemStatus> watchQuery$SystemStatus([
    WatchOptions$Query$SystemStatus? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$SystemStatus());

  void writeQuery$SystemStatus({
    required Query$SystemStatus data,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQuerySystemStatus),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$SystemStatus? readQuery$SystemStatus({bool optimistic = true}) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQuerySystemStatus),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$SystemStatus.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$SystemStatus> useQuery$SystemStatus([
  Options$Query$SystemStatus? options,
]) => graphql_flutter.useQuery(options ?? Options$Query$SystemStatus());
graphql.ObservableQuery<Query$SystemStatus> useWatchQuery$SystemStatus([
  WatchOptions$Query$SystemStatus? options,
]) =>
    graphql_flutter.useWatchQuery(options ?? WatchOptions$Query$SystemStatus());

class Query$SystemStatus$Widget
    extends graphql_flutter.Query<Query$SystemStatus> {
  Query$SystemStatus$Widget({
    widgets.Key? key,
    Options$Query$SystemStatus? options,
    required graphql_flutter.QueryBuilder<Query$SystemStatus> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$SystemStatus(),
         builder: builder,
       );
}

class Query$SystemStatus$systemStatus {
  Query$SystemStatus$systemStatus({
    required this.status,
    required this.appSchema,
    this.databaseSchema,
    required this.os,
    this.$__typename = 'SystemStatus',
  });

  factory Query$SystemStatus$systemStatus.fromJson(Map<String, dynamic> json) {
    final l$status = json['status'];
    final l$appSchema = json['appSchema'];
    final l$databaseSchema = json['databaseSchema'];
    final l$os = json['os'];
    final l$$__typename = json['__typename'];
    return Query$SystemStatus$systemStatus(
      status: fromJson$Enum$SystemStatusEnum((l$status as String)),
      appSchema: (l$appSchema as int),
      databaseSchema: (l$databaseSchema as int?),
      os: (l$os as String),
      $__typename: (l$$__typename as String),
    );
  }

  final Enum$SystemStatusEnum status;

  final int appSchema;

  final int? databaseSchema;

  final String os;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$status = status;
    _resultData['status'] = toJson$Enum$SystemStatusEnum(l$status);
    final l$appSchema = appSchema;
    _resultData['appSchema'] = l$appSchema;
    final l$databaseSchema = databaseSchema;
    _resultData['databaseSchema'] = l$databaseSchema;
    final l$os = os;
    _resultData['os'] = l$os;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$status = status;
    final l$appSchema = appSchema;
    final l$databaseSchema = databaseSchema;
    final l$os = os;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$status,
      l$appSchema,
      l$databaseSchema,
      l$os,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$SystemStatus$systemStatus ||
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
    final l$os = os;
    final lOther$os = other.os;
    if (l$os != lOther$os) {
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

extension UtilityExtension$Query$SystemStatus$systemStatus
    on Query$SystemStatus$systemStatus {
  CopyWith$Query$SystemStatus$systemStatus<Query$SystemStatus$systemStatus>
  get copyWith => CopyWith$Query$SystemStatus$systemStatus(this, (i) => i);
}

abstract class CopyWith$Query$SystemStatus$systemStatus<TRes> {
  factory CopyWith$Query$SystemStatus$systemStatus(
    Query$SystemStatus$systemStatus instance,
    TRes Function(Query$SystemStatus$systemStatus) then,
  ) = _CopyWithImpl$Query$SystemStatus$systemStatus;

  factory CopyWith$Query$SystemStatus$systemStatus.stub(TRes res) =
      _CopyWithStubImpl$Query$SystemStatus$systemStatus;

  TRes call({
    Enum$SystemStatusEnum? status,
    int? appSchema,
    int? databaseSchema,
    String? os,
    String? $__typename,
  });
}

class _CopyWithImpl$Query$SystemStatus$systemStatus<TRes>
    implements CopyWith$Query$SystemStatus$systemStatus<TRes> {
  _CopyWithImpl$Query$SystemStatus$systemStatus(this._instance, this._then);

  final Query$SystemStatus$systemStatus _instance;

  final TRes Function(Query$SystemStatus$systemStatus) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? status = _undefined,
    Object? appSchema = _undefined,
    Object? databaseSchema = _undefined,
    Object? os = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$SystemStatus$systemStatus(
      status: status == _undefined || status == null
          ? _instance.status
          : (status as Enum$SystemStatusEnum),
      appSchema: appSchema == _undefined || appSchema == null
          ? _instance.appSchema
          : (appSchema as int),
      databaseSchema: databaseSchema == _undefined
          ? _instance.databaseSchema
          : (databaseSchema as int?),
      os: os == _undefined || os == null ? _instance.os : (os as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$SystemStatus$systemStatus<TRes>
    implements CopyWith$Query$SystemStatus$systemStatus<TRes> {
  _CopyWithStubImpl$Query$SystemStatus$systemStatus(this._res);

  TRes _res;

  call({
    Enum$SystemStatusEnum? status,
    int? appSchema,
    int? databaseSchema,
    String? os,
    String? $__typename,
  }) => _res;
}

class Query$Configuration {
  Query$Configuration({
    required this.configuration,
    this.plugins,
    this.$__typename = 'Query',
  });

  factory Query$Configuration.fromJson(Map<String, dynamic> json) {
    final l$configuration = json['configuration'];
    final l$plugins = json['plugins'];
    final l$$__typename = json['__typename'];
    return Query$Configuration(
      configuration: Query$Configuration$configuration.fromJson(
        (l$configuration as Map<String, dynamic>),
      ),
      plugins: (l$plugins as List<dynamic>?)
          ?.map(
            (e) => Query$Configuration$plugins.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$Configuration$configuration configuration;

  final List<Query$Configuration$plugins>? plugins;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$configuration = configuration;
    _resultData['configuration'] = l$configuration.toJson();
    final l$plugins = plugins;
    _resultData['plugins'] = l$plugins?.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$configuration = configuration;
    final l$plugins = plugins;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$configuration,
      l$plugins == null ? null : Object.hashAll(l$plugins.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$Configuration || runtimeType != other.runtimeType) {
      return false;
    }
    final l$configuration = configuration;
    final lOther$configuration = other.configuration;
    if (l$configuration != lOther$configuration) {
      return false;
    }
    final l$plugins = plugins;
    final lOther$plugins = other.plugins;
    if (l$plugins != null && lOther$plugins != null) {
      if (l$plugins.length != lOther$plugins.length) {
        return false;
      }
      for (int i = 0; i < l$plugins.length; i++) {
        final l$plugins$entry = l$plugins[i];
        final lOther$plugins$entry = lOther$plugins[i];
        if (l$plugins$entry != lOther$plugins$entry) {
          return false;
        }
      }
    } else if (l$plugins != lOther$plugins) {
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

extension UtilityExtension$Query$Configuration on Query$Configuration {
  CopyWith$Query$Configuration<Query$Configuration> get copyWith =>
      CopyWith$Query$Configuration(this, (i) => i);
}

abstract class CopyWith$Query$Configuration<TRes> {
  factory CopyWith$Query$Configuration(
    Query$Configuration instance,
    TRes Function(Query$Configuration) then,
  ) = _CopyWithImpl$Query$Configuration;

  factory CopyWith$Query$Configuration.stub(TRes res) =
      _CopyWithStubImpl$Query$Configuration;

  TRes call({
    Query$Configuration$configuration? configuration,
    List<Query$Configuration$plugins>? plugins,
    String? $__typename,
  });
  CopyWith$Query$Configuration$configuration<TRes> get configuration;
  TRes plugins(
    Iterable<Query$Configuration$plugins>? Function(
      Iterable<
        CopyWith$Query$Configuration$plugins<Query$Configuration$plugins>
      >?,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$Configuration<TRes>
    implements CopyWith$Query$Configuration<TRes> {
  _CopyWithImpl$Query$Configuration(this._instance, this._then);

  final Query$Configuration _instance;

  final TRes Function(Query$Configuration) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? configuration = _undefined,
    Object? plugins = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$Configuration(
      configuration: configuration == _undefined || configuration == null
          ? _instance.configuration
          : (configuration as Query$Configuration$configuration),
      plugins: plugins == _undefined
          ? _instance.plugins
          : (plugins as List<Query$Configuration$plugins>?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$Configuration$configuration<TRes> get configuration {
    final local$configuration = _instance.configuration;
    return CopyWith$Query$Configuration$configuration(
      local$configuration,
      (e) => call(configuration: e),
    );
  }

  TRes plugins(
    Iterable<Query$Configuration$plugins>? Function(
      Iterable<
        CopyWith$Query$Configuration$plugins<Query$Configuration$plugins>
      >?,
    )
    _fn,
  ) => call(
    plugins: _fn(
      _instance.plugins?.map(
        (e) => CopyWith$Query$Configuration$plugins(e, (i) => i),
      ),
    )?.toList(),
  );
}

class _CopyWithStubImpl$Query$Configuration<TRes>
    implements CopyWith$Query$Configuration<TRes> {
  _CopyWithStubImpl$Query$Configuration(this._res);

  TRes _res;

  call({
    Query$Configuration$configuration? configuration,
    List<Query$Configuration$plugins>? plugins,
    String? $__typename,
  }) => _res;

  CopyWith$Query$Configuration$configuration<TRes> get configuration =>
      CopyWith$Query$Configuration$configuration.stub(_res);

  plugins(_fn) => _res;
}

const documentNodeQueryConfiguration = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'Configuration'),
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
                        name: NameNode(value: 'deleteTrashPath'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'maxStreamingTranscodeSize'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'maxTranscodeSize'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'createGalleriesFromFolders'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'stashBoxes'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: SelectionSetNode(
                          selections: [
                            FieldNode(
                              name: NameNode(value: 'endpoint'),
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
                  name: NameNode(value: 'interface'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FieldNode(
                        name: NameNode(value: 'sfwContentMode'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'menuItems'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'showStudioAsText'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'language'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'disableCustomizations'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'showScrubber'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'autostartVideo'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'continuePlaylistDefault'),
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
                  name: NameNode(value: 'defaults'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FieldNode(
                        name: NameNode(value: 'deleteFile'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'deleteGenerated'),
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
            name: NameNode(value: 'plugins'),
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
                  name: NameNode(value: 'enabled'),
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
Query$Configuration _parserFn$Query$Configuration(Map<String, dynamic> data) =>
    Query$Configuration.fromJson(data);
typedef OnQueryComplete$Query$Configuration = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$Configuration?,
);

class Options$Query$Configuration
    extends graphql.QueryOptions<Query$Configuration> {
  Options$Query$Configuration({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$Configuration? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$Configuration? onComplete,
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
                 data == null ? null : _parserFn$Query$Configuration(data),
               ),
         onError: onError,
         document: documentNodeQueryConfiguration,
         parserFn: _parserFn$Query$Configuration,
       );

  final OnQueryComplete$Query$Configuration? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$Configuration
    extends graphql.WatchQueryOptions<Query$Configuration> {
  WatchOptions$Query$Configuration({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$Configuration? typedOptimisticResult,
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
         document: documentNodeQueryConfiguration,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$Configuration,
       );
}

class FetchMoreOptions$Query$Configuration extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$Configuration({
    required graphql.UpdateQuery updateQuery,
  }) : super(
         updateQuery: updateQuery,
         document: documentNodeQueryConfiguration,
       );
}

extension ClientExtension$Query$Configuration on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$Configuration>> query$Configuration([
    Options$Query$Configuration? options,
  ]) async => await this.query(options ?? Options$Query$Configuration());

  graphql.ObservableQuery<Query$Configuration> watchQuery$Configuration([
    WatchOptions$Query$Configuration? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$Configuration());

  void writeQuery$Configuration({
    required Query$Configuration data,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryConfiguration),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$Configuration? readQuery$Configuration({bool optimistic = true}) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryConfiguration),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$Configuration.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$Configuration> useQuery$Configuration([
  Options$Query$Configuration? options,
]) => graphql_flutter.useQuery(options ?? Options$Query$Configuration());
graphql.ObservableQuery<Query$Configuration> useWatchQuery$Configuration([
  WatchOptions$Query$Configuration? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$Configuration(),
);

class Query$Configuration$Widget
    extends graphql_flutter.Query<Query$Configuration> {
  Query$Configuration$Widget({
    widgets.Key? key,
    Options$Query$Configuration? options,
    required graphql_flutter.QueryBuilder<Query$Configuration> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$Configuration(),
         builder: builder,
       );
}

class Query$Configuration$configuration {
  Query$Configuration$configuration({
    required this.general,
    required this.$interface,
    required this.defaults,
    required this.ui,
    this.$__typename = 'ConfigResult',
  });

  factory Query$Configuration$configuration.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$general = json['general'];
    final l$$interface = json['interface'];
    final l$defaults = json['defaults'];
    final l$ui = json['ui'];
    final l$$__typename = json['__typename'];
    return Query$Configuration$configuration(
      general: Query$Configuration$configuration$general.fromJson(
        (l$general as Map<String, dynamic>),
      ),
      $interface: Query$Configuration$configuration$interface.fromJson(
        (l$$interface as Map<String, dynamic>),
      ),
      defaults: Query$Configuration$configuration$defaults.fromJson(
        (l$defaults as Map<String, dynamic>),
      ),
      ui: mapFromJson(l$ui),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$Configuration$configuration$general general;

  final Query$Configuration$configuration$interface $interface;

  final Query$Configuration$configuration$defaults defaults;

  final Map<String, dynamic> ui;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$general = general;
    _resultData['general'] = l$general.toJson();
    final l$$interface = $interface;
    _resultData['interface'] = l$$interface.toJson();
    final l$defaults = defaults;
    _resultData['defaults'] = l$defaults.toJson();
    final l$ui = ui;
    _resultData['ui'] = mapToJson(l$ui);
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$general = general;
    final l$$interface = $interface;
    final l$defaults = defaults;
    final l$ui = ui;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$general,
      l$$interface,
      l$defaults,
      l$ui,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$Configuration$configuration ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$general = general;
    final lOther$general = other.general;
    if (l$general != lOther$general) {
      return false;
    }
    final l$$interface = $interface;
    final lOther$$interface = other.$interface;
    if (l$$interface != lOther$$interface) {
      return false;
    }
    final l$defaults = defaults;
    final lOther$defaults = other.defaults;
    if (l$defaults != lOther$defaults) {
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

extension UtilityExtension$Query$Configuration$configuration
    on Query$Configuration$configuration {
  CopyWith$Query$Configuration$configuration<Query$Configuration$configuration>
  get copyWith => CopyWith$Query$Configuration$configuration(this, (i) => i);
}

abstract class CopyWith$Query$Configuration$configuration<TRes> {
  factory CopyWith$Query$Configuration$configuration(
    Query$Configuration$configuration instance,
    TRes Function(Query$Configuration$configuration) then,
  ) = _CopyWithImpl$Query$Configuration$configuration;

  factory CopyWith$Query$Configuration$configuration.stub(TRes res) =
      _CopyWithStubImpl$Query$Configuration$configuration;

  TRes call({
    Query$Configuration$configuration$general? general,
    Query$Configuration$configuration$interface? $interface,
    Query$Configuration$configuration$defaults? defaults,
    Map<String, dynamic>? ui,
    String? $__typename,
  });
  CopyWith$Query$Configuration$configuration$general<TRes> get general;
  CopyWith$Query$Configuration$configuration$interface<TRes> get $interface;
  CopyWith$Query$Configuration$configuration$defaults<TRes> get defaults;
}

class _CopyWithImpl$Query$Configuration$configuration<TRes>
    implements CopyWith$Query$Configuration$configuration<TRes> {
  _CopyWithImpl$Query$Configuration$configuration(this._instance, this._then);

  final Query$Configuration$configuration _instance;

  final TRes Function(Query$Configuration$configuration) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? general = _undefined,
    Object? $interface = _undefined,
    Object? defaults = _undefined,
    Object? ui = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$Configuration$configuration(
      general: general == _undefined || general == null
          ? _instance.general
          : (general as Query$Configuration$configuration$general),
      $interface: $interface == _undefined || $interface == null
          ? _instance.$interface
          : ($interface as Query$Configuration$configuration$interface),
      defaults: defaults == _undefined || defaults == null
          ? _instance.defaults
          : (defaults as Query$Configuration$configuration$defaults),
      ui: ui == _undefined || ui == null
          ? _instance.ui
          : (ui as Map<String, dynamic>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$Configuration$configuration$general<TRes> get general {
    final local$general = _instance.general;
    return CopyWith$Query$Configuration$configuration$general(
      local$general,
      (e) => call(general: e),
    );
  }

  CopyWith$Query$Configuration$configuration$interface<TRes> get $interface {
    final local$$interface = _instance.$interface;
    return CopyWith$Query$Configuration$configuration$interface(
      local$$interface,
      (e) => call($interface: e),
    );
  }

  CopyWith$Query$Configuration$configuration$defaults<TRes> get defaults {
    final local$defaults = _instance.defaults;
    return CopyWith$Query$Configuration$configuration$defaults(
      local$defaults,
      (e) => call(defaults: e),
    );
  }
}

class _CopyWithStubImpl$Query$Configuration$configuration<TRes>
    implements CopyWith$Query$Configuration$configuration<TRes> {
  _CopyWithStubImpl$Query$Configuration$configuration(this._res);

  TRes _res;

  call({
    Query$Configuration$configuration$general? general,
    Query$Configuration$configuration$interface? $interface,
    Query$Configuration$configuration$defaults? defaults,
    Map<String, dynamic>? ui,
    String? $__typename,
  }) => _res;

  CopyWith$Query$Configuration$configuration$general<TRes> get general =>
      CopyWith$Query$Configuration$configuration$general.stub(_res);

  CopyWith$Query$Configuration$configuration$interface<TRes> get $interface =>
      CopyWith$Query$Configuration$configuration$interface.stub(_res);

  CopyWith$Query$Configuration$configuration$defaults<TRes> get defaults =>
      CopyWith$Query$Configuration$configuration$defaults.stub(_res);
}

class Query$Configuration$configuration$general {
  Query$Configuration$configuration$general({
    required this.deleteTrashPath,
    this.maxStreamingTranscodeSize,
    this.maxTranscodeSize,
    required this.createGalleriesFromFolders,
    required this.stashBoxes,
    this.$__typename = 'ConfigGeneralResult',
  });

  factory Query$Configuration$configuration$general.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$deleteTrashPath = json['deleteTrashPath'];
    final l$maxStreamingTranscodeSize = json['maxStreamingTranscodeSize'];
    final l$maxTranscodeSize = json['maxTranscodeSize'];
    final l$createGalleriesFromFolders = json['createGalleriesFromFolders'];
    final l$stashBoxes = json['stashBoxes'];
    final l$$__typename = json['__typename'];
    return Query$Configuration$configuration$general(
      deleteTrashPath: (l$deleteTrashPath as String),
      maxStreamingTranscodeSize: l$maxStreamingTranscodeSize == null
          ? null
          : fromJson$Enum$StreamingResolutionEnum(
              (l$maxStreamingTranscodeSize as String),
            ),
      maxTranscodeSize: l$maxTranscodeSize == null
          ? null
          : fromJson$Enum$StreamingResolutionEnum(
              (l$maxTranscodeSize as String),
            ),
      createGalleriesFromFolders: (l$createGalleriesFromFolders as bool),
      stashBoxes: (l$stashBoxes as List<dynamic>)
          .map(
            (e) =>
                Query$Configuration$configuration$general$stashBoxes.fromJson(
                  (e as Map<String, dynamic>),
                ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final String deleteTrashPath;

  final Enum$StreamingResolutionEnum? maxStreamingTranscodeSize;

  final Enum$StreamingResolutionEnum? maxTranscodeSize;

  final bool createGalleriesFromFolders;

  final List<Query$Configuration$configuration$general$stashBoxes> stashBoxes;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$deleteTrashPath = deleteTrashPath;
    _resultData['deleteTrashPath'] = l$deleteTrashPath;
    final l$maxStreamingTranscodeSize = maxStreamingTranscodeSize;
    _resultData['maxStreamingTranscodeSize'] =
        l$maxStreamingTranscodeSize == null
        ? null
        : toJson$Enum$StreamingResolutionEnum(l$maxStreamingTranscodeSize);
    final l$maxTranscodeSize = maxTranscodeSize;
    _resultData['maxTranscodeSize'] = l$maxTranscodeSize == null
        ? null
        : toJson$Enum$StreamingResolutionEnum(l$maxTranscodeSize);
    final l$createGalleriesFromFolders = createGalleriesFromFolders;
    _resultData['createGalleriesFromFolders'] = l$createGalleriesFromFolders;
    final l$stashBoxes = stashBoxes;
    _resultData['stashBoxes'] = l$stashBoxes.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$deleteTrashPath = deleteTrashPath;
    final l$maxStreamingTranscodeSize = maxStreamingTranscodeSize;
    final l$maxTranscodeSize = maxTranscodeSize;
    final l$createGalleriesFromFolders = createGalleriesFromFolders;
    final l$stashBoxes = stashBoxes;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$deleteTrashPath,
      l$maxStreamingTranscodeSize,
      l$maxTranscodeSize,
      l$createGalleriesFromFolders,
      Object.hashAll(l$stashBoxes.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$Configuration$configuration$general ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$deleteTrashPath = deleteTrashPath;
    final lOther$deleteTrashPath = other.deleteTrashPath;
    if (l$deleteTrashPath != lOther$deleteTrashPath) {
      return false;
    }
    final l$maxStreamingTranscodeSize = maxStreamingTranscodeSize;
    final lOther$maxStreamingTranscodeSize = other.maxStreamingTranscodeSize;
    if (l$maxStreamingTranscodeSize != lOther$maxStreamingTranscodeSize) {
      return false;
    }
    final l$maxTranscodeSize = maxTranscodeSize;
    final lOther$maxTranscodeSize = other.maxTranscodeSize;
    if (l$maxTranscodeSize != lOther$maxTranscodeSize) {
      return false;
    }
    final l$createGalleriesFromFolders = createGalleriesFromFolders;
    final lOther$createGalleriesFromFolders = other.createGalleriesFromFolders;
    if (l$createGalleriesFromFolders != lOther$createGalleriesFromFolders) {
      return false;
    }
    final l$stashBoxes = stashBoxes;
    final lOther$stashBoxes = other.stashBoxes;
    if (l$stashBoxes.length != lOther$stashBoxes.length) {
      return false;
    }
    for (int i = 0; i < l$stashBoxes.length; i++) {
      final l$stashBoxes$entry = l$stashBoxes[i];
      final lOther$stashBoxes$entry = lOther$stashBoxes[i];
      if (l$stashBoxes$entry != lOther$stashBoxes$entry) {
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

extension UtilityExtension$Query$Configuration$configuration$general
    on Query$Configuration$configuration$general {
  CopyWith$Query$Configuration$configuration$general<
    Query$Configuration$configuration$general
  >
  get copyWith =>
      CopyWith$Query$Configuration$configuration$general(this, (i) => i);
}

abstract class CopyWith$Query$Configuration$configuration$general<TRes> {
  factory CopyWith$Query$Configuration$configuration$general(
    Query$Configuration$configuration$general instance,
    TRes Function(Query$Configuration$configuration$general) then,
  ) = _CopyWithImpl$Query$Configuration$configuration$general;

  factory CopyWith$Query$Configuration$configuration$general.stub(TRes res) =
      _CopyWithStubImpl$Query$Configuration$configuration$general;

  TRes call({
    String? deleteTrashPath,
    Enum$StreamingResolutionEnum? maxStreamingTranscodeSize,
    Enum$StreamingResolutionEnum? maxTranscodeSize,
    bool? createGalleriesFromFolders,
    List<Query$Configuration$configuration$general$stashBoxes>? stashBoxes,
    String? $__typename,
  });
  TRes stashBoxes(
    Iterable<Query$Configuration$configuration$general$stashBoxes> Function(
      Iterable<
        CopyWith$Query$Configuration$configuration$general$stashBoxes<
          Query$Configuration$configuration$general$stashBoxes
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$Configuration$configuration$general<TRes>
    implements CopyWith$Query$Configuration$configuration$general<TRes> {
  _CopyWithImpl$Query$Configuration$configuration$general(
    this._instance,
    this._then,
  );

  final Query$Configuration$configuration$general _instance;

  final TRes Function(Query$Configuration$configuration$general) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? deleteTrashPath = _undefined,
    Object? maxStreamingTranscodeSize = _undefined,
    Object? maxTranscodeSize = _undefined,
    Object? createGalleriesFromFolders = _undefined,
    Object? stashBoxes = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$Configuration$configuration$general(
      deleteTrashPath: deleteTrashPath == _undefined || deleteTrashPath == null
          ? _instance.deleteTrashPath
          : (deleteTrashPath as String),
      maxStreamingTranscodeSize: maxStreamingTranscodeSize == _undefined
          ? _instance.maxStreamingTranscodeSize
          : (maxStreamingTranscodeSize as Enum$StreamingResolutionEnum?),
      maxTranscodeSize: maxTranscodeSize == _undefined
          ? _instance.maxTranscodeSize
          : (maxTranscodeSize as Enum$StreamingResolutionEnum?),
      createGalleriesFromFolders:
          createGalleriesFromFolders == _undefined ||
              createGalleriesFromFolders == null
          ? _instance.createGalleriesFromFolders
          : (createGalleriesFromFolders as bool),
      stashBoxes: stashBoxes == _undefined || stashBoxes == null
          ? _instance.stashBoxes
          : (stashBoxes
                as List<Query$Configuration$configuration$general$stashBoxes>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes stashBoxes(
    Iterable<Query$Configuration$configuration$general$stashBoxes> Function(
      Iterable<
        CopyWith$Query$Configuration$configuration$general$stashBoxes<
          Query$Configuration$configuration$general$stashBoxes
        >
      >,
    )
    _fn,
  ) => call(
    stashBoxes: _fn(
      _instance.stashBoxes.map(
        (e) => CopyWith$Query$Configuration$configuration$general$stashBoxes(
          e,
          (i) => i,
        ),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$Configuration$configuration$general<TRes>
    implements CopyWith$Query$Configuration$configuration$general<TRes> {
  _CopyWithStubImpl$Query$Configuration$configuration$general(this._res);

  TRes _res;

  call({
    String? deleteTrashPath,
    Enum$StreamingResolutionEnum? maxStreamingTranscodeSize,
    Enum$StreamingResolutionEnum? maxTranscodeSize,
    bool? createGalleriesFromFolders,
    List<Query$Configuration$configuration$general$stashBoxes>? stashBoxes,
    String? $__typename,
  }) => _res;

  stashBoxes(_fn) => _res;
}

class Query$Configuration$configuration$general$stashBoxes {
  Query$Configuration$configuration$general$stashBoxes({
    required this.endpoint,
    required this.name,
    this.$__typename = 'StashBox',
  });

  factory Query$Configuration$configuration$general$stashBoxes.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$endpoint = json['endpoint'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    return Query$Configuration$configuration$general$stashBoxes(
      endpoint: (l$endpoint as String),
      name: (l$name as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String endpoint;

  final String name;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$endpoint = endpoint;
    _resultData['endpoint'] = l$endpoint;
    final l$name = name;
    _resultData['name'] = l$name;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$endpoint = endpoint;
    final l$name = name;
    final l$$__typename = $__typename;
    return Object.hashAll([l$endpoint, l$name, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$Configuration$configuration$general$stashBoxes ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$endpoint = endpoint;
    final lOther$endpoint = other.endpoint;
    if (l$endpoint != lOther$endpoint) {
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

extension UtilityExtension$Query$Configuration$configuration$general$stashBoxes
    on Query$Configuration$configuration$general$stashBoxes {
  CopyWith$Query$Configuration$configuration$general$stashBoxes<
    Query$Configuration$configuration$general$stashBoxes
  >
  get copyWith => CopyWith$Query$Configuration$configuration$general$stashBoxes(
    this,
    (i) => i,
  );
}

abstract class CopyWith$Query$Configuration$configuration$general$stashBoxes<
  TRes
> {
  factory CopyWith$Query$Configuration$configuration$general$stashBoxes(
    Query$Configuration$configuration$general$stashBoxes instance,
    TRes Function(Query$Configuration$configuration$general$stashBoxes) then,
  ) = _CopyWithImpl$Query$Configuration$configuration$general$stashBoxes;

  factory CopyWith$Query$Configuration$configuration$general$stashBoxes.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$Configuration$configuration$general$stashBoxes;

  TRes call({String? endpoint, String? name, String? $__typename});
}

class _CopyWithImpl$Query$Configuration$configuration$general$stashBoxes<TRes>
    implements
        CopyWith$Query$Configuration$configuration$general$stashBoxes<TRes> {
  _CopyWithImpl$Query$Configuration$configuration$general$stashBoxes(
    this._instance,
    this._then,
  );

  final Query$Configuration$configuration$general$stashBoxes _instance;

  final TRes Function(Query$Configuration$configuration$general$stashBoxes)
  _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? endpoint = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$Configuration$configuration$general$stashBoxes(
      endpoint: endpoint == _undefined || endpoint == null
          ? _instance.endpoint
          : (endpoint as String),
      name: name == _undefined || name == null
          ? _instance.name
          : (name as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$Configuration$configuration$general$stashBoxes<
  TRes
>
    implements
        CopyWith$Query$Configuration$configuration$general$stashBoxes<TRes> {
  _CopyWithStubImpl$Query$Configuration$configuration$general$stashBoxes(
    this._res,
  );

  TRes _res;

  call({String? endpoint, String? name, String? $__typename}) => _res;
}

class Query$Configuration$configuration$interface {
  Query$Configuration$configuration$interface({
    required this.sfwContentMode,
    this.menuItems,
    this.showStudioAsText,
    this.language,
    this.disableCustomizations,
    this.showScrubber,
    this.autostartVideo,
    this.continuePlaylistDefault,
    this.$__typename = 'ConfigInterfaceResult',
  });

  factory Query$Configuration$configuration$interface.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$sfwContentMode = json['sfwContentMode'];
    final l$menuItems = json['menuItems'];
    final l$showStudioAsText = json['showStudioAsText'];
    final l$language = json['language'];
    final l$disableCustomizations = json['disableCustomizations'];
    final l$showScrubber = json['showScrubber'];
    final l$autostartVideo = json['autostartVideo'];
    final l$continuePlaylistDefault = json['continuePlaylistDefault'];
    final l$$__typename = json['__typename'];
    return Query$Configuration$configuration$interface(
      sfwContentMode: (l$sfwContentMode as bool),
      menuItems: (l$menuItems as List<dynamic>?)
          ?.map((e) => (e as String))
          .toList(),
      showStudioAsText: (l$showStudioAsText as bool?),
      language: (l$language as String?),
      disableCustomizations: (l$disableCustomizations as bool?),
      showScrubber: (l$showScrubber as bool?),
      autostartVideo: (l$autostartVideo as bool?),
      continuePlaylistDefault: (l$continuePlaylistDefault as bool?),
      $__typename: (l$$__typename as String),
    );
  }

  final bool sfwContentMode;

  final List<String>? menuItems;

  final bool? showStudioAsText;

  final String? language;

  final bool? disableCustomizations;

  final bool? showScrubber;

  final bool? autostartVideo;

  final bool? continuePlaylistDefault;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$sfwContentMode = sfwContentMode;
    _resultData['sfwContentMode'] = l$sfwContentMode;
    final l$menuItems = menuItems;
    _resultData['menuItems'] = l$menuItems?.map((e) => e).toList();
    final l$showStudioAsText = showStudioAsText;
    _resultData['showStudioAsText'] = l$showStudioAsText;
    final l$language = language;
    _resultData['language'] = l$language;
    final l$disableCustomizations = disableCustomizations;
    _resultData['disableCustomizations'] = l$disableCustomizations;
    final l$showScrubber = showScrubber;
    _resultData['showScrubber'] = l$showScrubber;
    final l$autostartVideo = autostartVideo;
    _resultData['autostartVideo'] = l$autostartVideo;
    final l$continuePlaylistDefault = continuePlaylistDefault;
    _resultData['continuePlaylistDefault'] = l$continuePlaylistDefault;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$sfwContentMode = sfwContentMode;
    final l$menuItems = menuItems;
    final l$showStudioAsText = showStudioAsText;
    final l$language = language;
    final l$disableCustomizations = disableCustomizations;
    final l$showScrubber = showScrubber;
    final l$autostartVideo = autostartVideo;
    final l$continuePlaylistDefault = continuePlaylistDefault;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$sfwContentMode,
      l$menuItems == null ? null : Object.hashAll(l$menuItems.map((v) => v)),
      l$showStudioAsText,
      l$language,
      l$disableCustomizations,
      l$showScrubber,
      l$autostartVideo,
      l$continuePlaylistDefault,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$Configuration$configuration$interface ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$sfwContentMode = sfwContentMode;
    final lOther$sfwContentMode = other.sfwContentMode;
    if (l$sfwContentMode != lOther$sfwContentMode) {
      return false;
    }
    final l$menuItems = menuItems;
    final lOther$menuItems = other.menuItems;
    if (l$menuItems != null && lOther$menuItems != null) {
      if (l$menuItems.length != lOther$menuItems.length) {
        return false;
      }
      for (int i = 0; i < l$menuItems.length; i++) {
        final l$menuItems$entry = l$menuItems[i];
        final lOther$menuItems$entry = lOther$menuItems[i];
        if (l$menuItems$entry != lOther$menuItems$entry) {
          return false;
        }
      }
    } else if (l$menuItems != lOther$menuItems) {
      return false;
    }
    final l$showStudioAsText = showStudioAsText;
    final lOther$showStudioAsText = other.showStudioAsText;
    if (l$showStudioAsText != lOther$showStudioAsText) {
      return false;
    }
    final l$language = language;
    final lOther$language = other.language;
    if (l$language != lOther$language) {
      return false;
    }
    final l$disableCustomizations = disableCustomizations;
    final lOther$disableCustomizations = other.disableCustomizations;
    if (l$disableCustomizations != lOther$disableCustomizations) {
      return false;
    }
    final l$showScrubber = showScrubber;
    final lOther$showScrubber = other.showScrubber;
    if (l$showScrubber != lOther$showScrubber) {
      return false;
    }
    final l$autostartVideo = autostartVideo;
    final lOther$autostartVideo = other.autostartVideo;
    if (l$autostartVideo != lOther$autostartVideo) {
      return false;
    }
    final l$continuePlaylistDefault = continuePlaylistDefault;
    final lOther$continuePlaylistDefault = other.continuePlaylistDefault;
    if (l$continuePlaylistDefault != lOther$continuePlaylistDefault) {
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

extension UtilityExtension$Query$Configuration$configuration$interface
    on Query$Configuration$configuration$interface {
  CopyWith$Query$Configuration$configuration$interface<
    Query$Configuration$configuration$interface
  >
  get copyWith =>
      CopyWith$Query$Configuration$configuration$interface(this, (i) => i);
}

abstract class CopyWith$Query$Configuration$configuration$interface<TRes> {
  factory CopyWith$Query$Configuration$configuration$interface(
    Query$Configuration$configuration$interface instance,
    TRes Function(Query$Configuration$configuration$interface) then,
  ) = _CopyWithImpl$Query$Configuration$configuration$interface;

  factory CopyWith$Query$Configuration$configuration$interface.stub(TRes res) =
      _CopyWithStubImpl$Query$Configuration$configuration$interface;

  TRes call({
    bool? sfwContentMode,
    List<String>? menuItems,
    bool? showStudioAsText,
    String? language,
    bool? disableCustomizations,
    bool? showScrubber,
    bool? autostartVideo,
    bool? continuePlaylistDefault,
    String? $__typename,
  });
}

class _CopyWithImpl$Query$Configuration$configuration$interface<TRes>
    implements CopyWith$Query$Configuration$configuration$interface<TRes> {
  _CopyWithImpl$Query$Configuration$configuration$interface(
    this._instance,
    this._then,
  );

  final Query$Configuration$configuration$interface _instance;

  final TRes Function(Query$Configuration$configuration$interface) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? sfwContentMode = _undefined,
    Object? menuItems = _undefined,
    Object? showStudioAsText = _undefined,
    Object? language = _undefined,
    Object? disableCustomizations = _undefined,
    Object? showScrubber = _undefined,
    Object? autostartVideo = _undefined,
    Object? continuePlaylistDefault = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$Configuration$configuration$interface(
      sfwContentMode: sfwContentMode == _undefined || sfwContentMode == null
          ? _instance.sfwContentMode
          : (sfwContentMode as bool),
      menuItems: menuItems == _undefined
          ? _instance.menuItems
          : (menuItems as List<String>?),
      showStudioAsText: showStudioAsText == _undefined
          ? _instance.showStudioAsText
          : (showStudioAsText as bool?),
      language: language == _undefined
          ? _instance.language
          : (language as String?),
      disableCustomizations: disableCustomizations == _undefined
          ? _instance.disableCustomizations
          : (disableCustomizations as bool?),
      showScrubber: showScrubber == _undefined
          ? _instance.showScrubber
          : (showScrubber as bool?),
      autostartVideo: autostartVideo == _undefined
          ? _instance.autostartVideo
          : (autostartVideo as bool?),
      continuePlaylistDefault: continuePlaylistDefault == _undefined
          ? _instance.continuePlaylistDefault
          : (continuePlaylistDefault as bool?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$Configuration$configuration$interface<TRes>
    implements CopyWith$Query$Configuration$configuration$interface<TRes> {
  _CopyWithStubImpl$Query$Configuration$configuration$interface(this._res);

  TRes _res;

  call({
    bool? sfwContentMode,
    List<String>? menuItems,
    bool? showStudioAsText,
    String? language,
    bool? disableCustomizations,
    bool? showScrubber,
    bool? autostartVideo,
    bool? continuePlaylistDefault,
    String? $__typename,
  }) => _res;
}

class Query$Configuration$configuration$defaults {
  Query$Configuration$configuration$defaults({
    this.deleteFile,
    this.deleteGenerated,
    this.$__typename = 'ConfigDefaultSettingsResult',
  });

  factory Query$Configuration$configuration$defaults.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$deleteFile = json['deleteFile'];
    final l$deleteGenerated = json['deleteGenerated'];
    final l$$__typename = json['__typename'];
    return Query$Configuration$configuration$defaults(
      deleteFile: (l$deleteFile as bool?),
      deleteGenerated: (l$deleteGenerated as bool?),
      $__typename: (l$$__typename as String),
    );
  }

  final bool? deleteFile;

  final bool? deleteGenerated;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$deleteFile = deleteFile;
    _resultData['deleteFile'] = l$deleteFile;
    final l$deleteGenerated = deleteGenerated;
    _resultData['deleteGenerated'] = l$deleteGenerated;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$deleteFile = deleteFile;
    final l$deleteGenerated = deleteGenerated;
    final l$$__typename = $__typename;
    return Object.hashAll([l$deleteFile, l$deleteGenerated, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$Configuration$configuration$defaults ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$deleteFile = deleteFile;
    final lOther$deleteFile = other.deleteFile;
    if (l$deleteFile != lOther$deleteFile) {
      return false;
    }
    final l$deleteGenerated = deleteGenerated;
    final lOther$deleteGenerated = other.deleteGenerated;
    if (l$deleteGenerated != lOther$deleteGenerated) {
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

extension UtilityExtension$Query$Configuration$configuration$defaults
    on Query$Configuration$configuration$defaults {
  CopyWith$Query$Configuration$configuration$defaults<
    Query$Configuration$configuration$defaults
  >
  get copyWith =>
      CopyWith$Query$Configuration$configuration$defaults(this, (i) => i);
}

abstract class CopyWith$Query$Configuration$configuration$defaults<TRes> {
  factory CopyWith$Query$Configuration$configuration$defaults(
    Query$Configuration$configuration$defaults instance,
    TRes Function(Query$Configuration$configuration$defaults) then,
  ) = _CopyWithImpl$Query$Configuration$configuration$defaults;

  factory CopyWith$Query$Configuration$configuration$defaults.stub(TRes res) =
      _CopyWithStubImpl$Query$Configuration$configuration$defaults;

  TRes call({bool? deleteFile, bool? deleteGenerated, String? $__typename});
}

class _CopyWithImpl$Query$Configuration$configuration$defaults<TRes>
    implements CopyWith$Query$Configuration$configuration$defaults<TRes> {
  _CopyWithImpl$Query$Configuration$configuration$defaults(
    this._instance,
    this._then,
  );

  final Query$Configuration$configuration$defaults _instance;

  final TRes Function(Query$Configuration$configuration$defaults) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? deleteFile = _undefined,
    Object? deleteGenerated = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$Configuration$configuration$defaults(
      deleteFile: deleteFile == _undefined
          ? _instance.deleteFile
          : (deleteFile as bool?),
      deleteGenerated: deleteGenerated == _undefined
          ? _instance.deleteGenerated
          : (deleteGenerated as bool?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$Configuration$configuration$defaults<TRes>
    implements CopyWith$Query$Configuration$configuration$defaults<TRes> {
  _CopyWithStubImpl$Query$Configuration$configuration$defaults(this._res);

  TRes _res;

  call({bool? deleteFile, bool? deleteGenerated, String? $__typename}) => _res;
}

class Query$Configuration$plugins {
  Query$Configuration$plugins({
    required this.id,
    required this.name,
    required this.enabled,
    this.$__typename = 'Plugin',
  });

  factory Query$Configuration$plugins.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$enabled = json['enabled'];
    final l$$__typename = json['__typename'];
    return Query$Configuration$plugins(
      id: (l$id as String),
      name: (l$name as String),
      enabled: (l$enabled as bool),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String name;

  final bool enabled;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$name = name;
    _resultData['name'] = l$name;
    final l$enabled = enabled;
    _resultData['enabled'] = l$enabled;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$name = name;
    final l$enabled = enabled;
    final l$$__typename = $__typename;
    return Object.hashAll([l$id, l$name, l$enabled, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$Configuration$plugins ||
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
    final l$enabled = enabled;
    final lOther$enabled = other.enabled;
    if (l$enabled != lOther$enabled) {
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

extension UtilityExtension$Query$Configuration$plugins
    on Query$Configuration$plugins {
  CopyWith$Query$Configuration$plugins<Query$Configuration$plugins>
  get copyWith => CopyWith$Query$Configuration$plugins(this, (i) => i);
}

abstract class CopyWith$Query$Configuration$plugins<TRes> {
  factory CopyWith$Query$Configuration$plugins(
    Query$Configuration$plugins instance,
    TRes Function(Query$Configuration$plugins) then,
  ) = _CopyWithImpl$Query$Configuration$plugins;

  factory CopyWith$Query$Configuration$plugins.stub(TRes res) =
      _CopyWithStubImpl$Query$Configuration$plugins;

  TRes call({String? id, String? name, bool? enabled, String? $__typename});
}

class _CopyWithImpl$Query$Configuration$plugins<TRes>
    implements CopyWith$Query$Configuration$plugins<TRes> {
  _CopyWithImpl$Query$Configuration$plugins(this._instance, this._then);

  final Query$Configuration$plugins _instance;

  final TRes Function(Query$Configuration$plugins) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? enabled = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$Configuration$plugins(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      name: name == _undefined || name == null
          ? _instance.name
          : (name as String),
      enabled: enabled == _undefined || enabled == null
          ? _instance.enabled
          : (enabled as bool),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$Configuration$plugins<TRes>
    implements CopyWith$Query$Configuration$plugins<TRes> {
  _CopyWithStubImpl$Query$Configuration$plugins(this._res);

  TRes _res;

  call({String? id, String? name, bool? enabled, String? $__typename}) => _res;
}

class Query$Stats {
  Query$Stats({required this.stats, this.$__typename = 'Query'});

  factory Query$Stats.fromJson(Map<String, dynamic> json) {
    final l$stats = json['stats'];
    final l$$__typename = json['__typename'];
    return Query$Stats(
      stats: Query$Stats$stats.fromJson((l$stats as Map<String, dynamic>)),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$Stats$stats stats;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$stats = stats;
    _resultData['stats'] = l$stats.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$stats = stats;
    final l$$__typename = $__typename;
    return Object.hashAll([l$stats, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$Stats || runtimeType != other.runtimeType) {
      return false;
    }
    final l$stats = stats;
    final lOther$stats = other.stats;
    if (l$stats != lOther$stats) {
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

extension UtilityExtension$Query$Stats on Query$Stats {
  CopyWith$Query$Stats<Query$Stats> get copyWith =>
      CopyWith$Query$Stats(this, (i) => i);
}

abstract class CopyWith$Query$Stats<TRes> {
  factory CopyWith$Query$Stats(
    Query$Stats instance,
    TRes Function(Query$Stats) then,
  ) = _CopyWithImpl$Query$Stats;

  factory CopyWith$Query$Stats.stub(TRes res) = _CopyWithStubImpl$Query$Stats;

  TRes call({Query$Stats$stats? stats, String? $__typename});
  CopyWith$Query$Stats$stats<TRes> get stats;
}

class _CopyWithImpl$Query$Stats<TRes> implements CopyWith$Query$Stats<TRes> {
  _CopyWithImpl$Query$Stats(this._instance, this._then);

  final Query$Stats _instance;

  final TRes Function(Query$Stats) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? stats = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$Stats(
          stats: stats == _undefined || stats == null
              ? _instance.stats
              : (stats as Query$Stats$stats),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );

  CopyWith$Query$Stats$stats<TRes> get stats {
    final local$stats = _instance.stats;
    return CopyWith$Query$Stats$stats(local$stats, (e) => call(stats: e));
  }
}

class _CopyWithStubImpl$Query$Stats<TRes>
    implements CopyWith$Query$Stats<TRes> {
  _CopyWithStubImpl$Query$Stats(this._res);

  TRes _res;

  call({Query$Stats$stats? stats, String? $__typename}) => _res;

  CopyWith$Query$Stats$stats<TRes> get stats =>
      CopyWith$Query$Stats$stats.stub(_res);
}

const documentNodeQueryStats = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'Stats'),
      variableDefinitions: [],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'stats'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'scene_count'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'scenes_size'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'scenes_duration'),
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
                  name: NameNode(value: 'images_size'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'gallery_count'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'performer_count'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'studio_count'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'group_count'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'tag_count'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'total_o_count'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'total_play_duration'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'total_play_count'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'scenes_played'),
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
Query$Stats _parserFn$Query$Stats(Map<String, dynamic> data) =>
    Query$Stats.fromJson(data);
typedef OnQueryComplete$Query$Stats = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$Stats?,
);

class Options$Query$Stats extends graphql.QueryOptions<Query$Stats> {
  Options$Query$Stats({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$Stats? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$Stats? onComplete,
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
                 data == null ? null : _parserFn$Query$Stats(data),
               ),
         onError: onError,
         document: documentNodeQueryStats,
         parserFn: _parserFn$Query$Stats,
       );

  final OnQueryComplete$Query$Stats? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$Stats extends graphql.WatchQueryOptions<Query$Stats> {
  WatchOptions$Query$Stats({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$Stats? typedOptimisticResult,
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
         document: documentNodeQueryStats,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$Stats,
       );
}

class FetchMoreOptions$Query$Stats extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$Stats({required graphql.UpdateQuery updateQuery})
    : super(updateQuery: updateQuery, document: documentNodeQueryStats);
}

extension ClientExtension$Query$Stats on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$Stats>> query$Stats([
    Options$Query$Stats? options,
  ]) async => await this.query(options ?? Options$Query$Stats());

  graphql.ObservableQuery<Query$Stats> watchQuery$Stats([
    WatchOptions$Query$Stats? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$Stats());

  void writeQuery$Stats({required Query$Stats data, bool broadcast = true}) =>
      this.writeQuery(
        graphql.Request(
          operation: graphql.Operation(document: documentNodeQueryStats),
        ),
        data: data.toJson(),
        broadcast: broadcast,
      );

  Query$Stats? readQuery$Stats({bool optimistic = true}) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryStats),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$Stats.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$Stats> useQuery$Stats([
  Options$Query$Stats? options,
]) => graphql_flutter.useQuery(options ?? Options$Query$Stats());
graphql.ObservableQuery<Query$Stats> useWatchQuery$Stats([
  WatchOptions$Query$Stats? options,
]) => graphql_flutter.useWatchQuery(options ?? WatchOptions$Query$Stats());

class Query$Stats$Widget extends graphql_flutter.Query<Query$Stats> {
  Query$Stats$Widget({
    widgets.Key? key,
    Options$Query$Stats? options,
    required graphql_flutter.QueryBuilder<Query$Stats> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$Stats(),
         builder: builder,
       );
}

class Query$Stats$stats {
  Query$Stats$stats({
    required this.scene_count,
    required this.scenes_size,
    required this.scenes_duration,
    required this.image_count,
    required this.images_size,
    required this.gallery_count,
    required this.performer_count,
    required this.studio_count,
    required this.group_count,
    required this.tag_count,
    required this.total_o_count,
    required this.total_play_duration,
    required this.total_play_count,
    required this.scenes_played,
    this.$__typename = 'StatsResultType',
  });

  factory Query$Stats$stats.fromJson(Map<String, dynamic> json) {
    final l$scene_count = json['scene_count'];
    final l$scenes_size = json['scenes_size'];
    final l$scenes_duration = json['scenes_duration'];
    final l$image_count = json['image_count'];
    final l$images_size = json['images_size'];
    final l$gallery_count = json['gallery_count'];
    final l$performer_count = json['performer_count'];
    final l$studio_count = json['studio_count'];
    final l$group_count = json['group_count'];
    final l$tag_count = json['tag_count'];
    final l$total_o_count = json['total_o_count'];
    final l$total_play_duration = json['total_play_duration'];
    final l$total_play_count = json['total_play_count'];
    final l$scenes_played = json['scenes_played'];
    final l$$__typename = json['__typename'];
    return Query$Stats$stats(
      scene_count: (l$scene_count as int),
      scenes_size: (l$scenes_size as num).toDouble(),
      scenes_duration: (l$scenes_duration as num).toDouble(),
      image_count: (l$image_count as int),
      images_size: (l$images_size as num).toDouble(),
      gallery_count: (l$gallery_count as int),
      performer_count: (l$performer_count as int),
      studio_count: (l$studio_count as int),
      group_count: (l$group_count as int),
      tag_count: (l$tag_count as int),
      total_o_count: (l$total_o_count as int),
      total_play_duration: (l$total_play_duration as num).toDouble(),
      total_play_count: (l$total_play_count as int),
      scenes_played: (l$scenes_played as int),
      $__typename: (l$$__typename as String),
    );
  }

  final int scene_count;

  final double scenes_size;

  final double scenes_duration;

  final int image_count;

  final double images_size;

  final int gallery_count;

  final int performer_count;

  final int studio_count;

  final int group_count;

  final int tag_count;

  final int total_o_count;

  final double total_play_duration;

  final int total_play_count;

  final int scenes_played;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$scene_count = scene_count;
    _resultData['scene_count'] = l$scene_count;
    final l$scenes_size = scenes_size;
    _resultData['scenes_size'] = l$scenes_size;
    final l$scenes_duration = scenes_duration;
    _resultData['scenes_duration'] = l$scenes_duration;
    final l$image_count = image_count;
    _resultData['image_count'] = l$image_count;
    final l$images_size = images_size;
    _resultData['images_size'] = l$images_size;
    final l$gallery_count = gallery_count;
    _resultData['gallery_count'] = l$gallery_count;
    final l$performer_count = performer_count;
    _resultData['performer_count'] = l$performer_count;
    final l$studio_count = studio_count;
    _resultData['studio_count'] = l$studio_count;
    final l$group_count = group_count;
    _resultData['group_count'] = l$group_count;
    final l$tag_count = tag_count;
    _resultData['tag_count'] = l$tag_count;
    final l$total_o_count = total_o_count;
    _resultData['total_o_count'] = l$total_o_count;
    final l$total_play_duration = total_play_duration;
    _resultData['total_play_duration'] = l$total_play_duration;
    final l$total_play_count = total_play_count;
    _resultData['total_play_count'] = l$total_play_count;
    final l$scenes_played = scenes_played;
    _resultData['scenes_played'] = l$scenes_played;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$scene_count = scene_count;
    final l$scenes_size = scenes_size;
    final l$scenes_duration = scenes_duration;
    final l$image_count = image_count;
    final l$images_size = images_size;
    final l$gallery_count = gallery_count;
    final l$performer_count = performer_count;
    final l$studio_count = studio_count;
    final l$group_count = group_count;
    final l$tag_count = tag_count;
    final l$total_o_count = total_o_count;
    final l$total_play_duration = total_play_duration;
    final l$total_play_count = total_play_count;
    final l$scenes_played = scenes_played;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$scene_count,
      l$scenes_size,
      l$scenes_duration,
      l$image_count,
      l$images_size,
      l$gallery_count,
      l$performer_count,
      l$studio_count,
      l$group_count,
      l$tag_count,
      l$total_o_count,
      l$total_play_duration,
      l$total_play_count,
      l$scenes_played,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$Stats$stats || runtimeType != other.runtimeType) {
      return false;
    }
    final l$scene_count = scene_count;
    final lOther$scene_count = other.scene_count;
    if (l$scene_count != lOther$scene_count) {
      return false;
    }
    final l$scenes_size = scenes_size;
    final lOther$scenes_size = other.scenes_size;
    if (l$scenes_size != lOther$scenes_size) {
      return false;
    }
    final l$scenes_duration = scenes_duration;
    final lOther$scenes_duration = other.scenes_duration;
    if (l$scenes_duration != lOther$scenes_duration) {
      return false;
    }
    final l$image_count = image_count;
    final lOther$image_count = other.image_count;
    if (l$image_count != lOther$image_count) {
      return false;
    }
    final l$images_size = images_size;
    final lOther$images_size = other.images_size;
    if (l$images_size != lOther$images_size) {
      return false;
    }
    final l$gallery_count = gallery_count;
    final lOther$gallery_count = other.gallery_count;
    if (l$gallery_count != lOther$gallery_count) {
      return false;
    }
    final l$performer_count = performer_count;
    final lOther$performer_count = other.performer_count;
    if (l$performer_count != lOther$performer_count) {
      return false;
    }
    final l$studio_count = studio_count;
    final lOther$studio_count = other.studio_count;
    if (l$studio_count != lOther$studio_count) {
      return false;
    }
    final l$group_count = group_count;
    final lOther$group_count = other.group_count;
    if (l$group_count != lOther$group_count) {
      return false;
    }
    final l$tag_count = tag_count;
    final lOther$tag_count = other.tag_count;
    if (l$tag_count != lOther$tag_count) {
      return false;
    }
    final l$total_o_count = total_o_count;
    final lOther$total_o_count = other.total_o_count;
    if (l$total_o_count != lOther$total_o_count) {
      return false;
    }
    final l$total_play_duration = total_play_duration;
    final lOther$total_play_duration = other.total_play_duration;
    if (l$total_play_duration != lOther$total_play_duration) {
      return false;
    }
    final l$total_play_count = total_play_count;
    final lOther$total_play_count = other.total_play_count;
    if (l$total_play_count != lOther$total_play_count) {
      return false;
    }
    final l$scenes_played = scenes_played;
    final lOther$scenes_played = other.scenes_played;
    if (l$scenes_played != lOther$scenes_played) {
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

extension UtilityExtension$Query$Stats$stats on Query$Stats$stats {
  CopyWith$Query$Stats$stats<Query$Stats$stats> get copyWith =>
      CopyWith$Query$Stats$stats(this, (i) => i);
}

abstract class CopyWith$Query$Stats$stats<TRes> {
  factory CopyWith$Query$Stats$stats(
    Query$Stats$stats instance,
    TRes Function(Query$Stats$stats) then,
  ) = _CopyWithImpl$Query$Stats$stats;

  factory CopyWith$Query$Stats$stats.stub(TRes res) =
      _CopyWithStubImpl$Query$Stats$stats;

  TRes call({
    int? scene_count,
    double? scenes_size,
    double? scenes_duration,
    int? image_count,
    double? images_size,
    int? gallery_count,
    int? performer_count,
    int? studio_count,
    int? group_count,
    int? tag_count,
    int? total_o_count,
    double? total_play_duration,
    int? total_play_count,
    int? scenes_played,
    String? $__typename,
  });
}

class _CopyWithImpl$Query$Stats$stats<TRes>
    implements CopyWith$Query$Stats$stats<TRes> {
  _CopyWithImpl$Query$Stats$stats(this._instance, this._then);

  final Query$Stats$stats _instance;

  final TRes Function(Query$Stats$stats) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? scene_count = _undefined,
    Object? scenes_size = _undefined,
    Object? scenes_duration = _undefined,
    Object? image_count = _undefined,
    Object? images_size = _undefined,
    Object? gallery_count = _undefined,
    Object? performer_count = _undefined,
    Object? studio_count = _undefined,
    Object? group_count = _undefined,
    Object? tag_count = _undefined,
    Object? total_o_count = _undefined,
    Object? total_play_duration = _undefined,
    Object? total_play_count = _undefined,
    Object? scenes_played = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$Stats$stats(
      scene_count: scene_count == _undefined || scene_count == null
          ? _instance.scene_count
          : (scene_count as int),
      scenes_size: scenes_size == _undefined || scenes_size == null
          ? _instance.scenes_size
          : (scenes_size as double),
      scenes_duration: scenes_duration == _undefined || scenes_duration == null
          ? _instance.scenes_duration
          : (scenes_duration as double),
      image_count: image_count == _undefined || image_count == null
          ? _instance.image_count
          : (image_count as int),
      images_size: images_size == _undefined || images_size == null
          ? _instance.images_size
          : (images_size as double),
      gallery_count: gallery_count == _undefined || gallery_count == null
          ? _instance.gallery_count
          : (gallery_count as int),
      performer_count: performer_count == _undefined || performer_count == null
          ? _instance.performer_count
          : (performer_count as int),
      studio_count: studio_count == _undefined || studio_count == null
          ? _instance.studio_count
          : (studio_count as int),
      group_count: group_count == _undefined || group_count == null
          ? _instance.group_count
          : (group_count as int),
      tag_count: tag_count == _undefined || tag_count == null
          ? _instance.tag_count
          : (tag_count as int),
      total_o_count: total_o_count == _undefined || total_o_count == null
          ? _instance.total_o_count
          : (total_o_count as int),
      total_play_duration:
          total_play_duration == _undefined || total_play_duration == null
          ? _instance.total_play_duration
          : (total_play_duration as double),
      total_play_count:
          total_play_count == _undefined || total_play_count == null
          ? _instance.total_play_count
          : (total_play_count as int),
      scenes_played: scenes_played == _undefined || scenes_played == null
          ? _instance.scenes_played
          : (scenes_played as int),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$Stats$stats<TRes>
    implements CopyWith$Query$Stats$stats<TRes> {
  _CopyWithStubImpl$Query$Stats$stats(this._res);

  TRes _res;

  call({
    int? scene_count,
    double? scenes_size,
    double? scenes_duration,
    int? image_count,
    double? images_size,
    int? gallery_count,
    int? performer_count,
    int? studio_count,
    int? group_count,
    int? tag_count,
    int? total_o_count,
    double? total_play_duration,
    int? total_play_count,
    int? scenes_played,
    String? $__typename,
  }) => _res;
}
