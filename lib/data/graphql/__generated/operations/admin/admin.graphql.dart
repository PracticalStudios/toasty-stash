import '../../schema/types/job.graphql.dart';
import '../../schema/types/logging.graphql.dart';

import 'dart:async';

import 'package:champ/data/graphql/scalars.dart';
import 'package:flutter/widgets.dart' as widgets;
import 'package:gql/ast.dart';
import 'package:graphql/client.dart' as graphql;
import 'package:graphql_flutter/graphql_flutter.dart' as graphql_flutter;

class Fragment$AdminJob {
  Fragment$AdminJob({
    required this.id,
    required this.status,
    this.subTasks,
    required this.description,
    this.progress,
    this.startTime,
    this.endTime,
    required this.addTime,
    this.error,
    this.$__typename = 'Job',
  });

  factory Fragment$AdminJob.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$status = json['status'];
    final l$subTasks = json['subTasks'];
    final l$description = json['description'];
    final l$progress = json['progress'];
    final l$startTime = json['startTime'];
    final l$endTime = json['endTime'];
    final l$addTime = json['addTime'];
    final l$error = json['error'];
    final l$$__typename = json['__typename'];
    return Fragment$AdminJob(
      id: (l$id as String),
      status: fromJson$Enum$JobStatus((l$status as String)),
      subTasks: (l$subTasks as List<dynamic>?)
          ?.map((e) => (e as String))
          .toList(),
      description: (l$description as String),
      progress: (l$progress as num?)?.toDouble(),
      startTime: l$startTime == null ? null : timeFromJson(l$startTime),
      endTime: l$endTime == null ? null : timeFromJson(l$endTime),
      addTime: timeFromJson(l$addTime),
      error: (l$error as String?),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final Enum$JobStatus status;

  final List<String>? subTasks;

  final String description;

  final double? progress;

  final DateTime? startTime;

  final DateTime? endTime;

  final DateTime addTime;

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
    final l$startTime = startTime;
    _resultData['startTime'] = l$startTime == null
        ? null
        : timeToJson(l$startTime);
    final l$endTime = endTime;
    _resultData['endTime'] = l$endTime == null ? null : timeToJson(l$endTime);
    final l$addTime = addTime;
    _resultData['addTime'] = timeToJson(l$addTime);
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
    final l$startTime = startTime;
    final l$endTime = endTime;
    final l$addTime = addTime;
    final l$error = error;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$status,
      l$subTasks == null ? null : Object.hashAll(l$subTasks.map((v) => v)),
      l$description,
      l$progress,
      l$startTime,
      l$endTime,
      l$addTime,
      l$error,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$AdminJob || runtimeType != other.runtimeType) {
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
    final l$startTime = startTime;
    final lOther$startTime = other.startTime;
    if (l$startTime != lOther$startTime) {
      return false;
    }
    final l$endTime = endTime;
    final lOther$endTime = other.endTime;
    if (l$endTime != lOther$endTime) {
      return false;
    }
    final l$addTime = addTime;
    final lOther$addTime = other.addTime;
    if (l$addTime != lOther$addTime) {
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

extension UtilityExtension$Fragment$AdminJob on Fragment$AdminJob {
  CopyWith$Fragment$AdminJob<Fragment$AdminJob> get copyWith =>
      CopyWith$Fragment$AdminJob(this, (i) => i);
}

abstract class CopyWith$Fragment$AdminJob<TRes> {
  factory CopyWith$Fragment$AdminJob(
    Fragment$AdminJob instance,
    TRes Function(Fragment$AdminJob) then,
  ) = _CopyWithImpl$Fragment$AdminJob;

  factory CopyWith$Fragment$AdminJob.stub(TRes res) =
      _CopyWithStubImpl$Fragment$AdminJob;

  TRes call({
    String? id,
    Enum$JobStatus? status,
    List<String>? subTasks,
    String? description,
    double? progress,
    DateTime? startTime,
    DateTime? endTime,
    DateTime? addTime,
    String? error,
    String? $__typename,
  });
}

class _CopyWithImpl$Fragment$AdminJob<TRes>
    implements CopyWith$Fragment$AdminJob<TRes> {
  _CopyWithImpl$Fragment$AdminJob(this._instance, this._then);

  final Fragment$AdminJob _instance;

  final TRes Function(Fragment$AdminJob) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? status = _undefined,
    Object? subTasks = _undefined,
    Object? description = _undefined,
    Object? progress = _undefined,
    Object? startTime = _undefined,
    Object? endTime = _undefined,
    Object? addTime = _undefined,
    Object? error = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$AdminJob(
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
      startTime: startTime == _undefined
          ? _instance.startTime
          : (startTime as DateTime?),
      endTime: endTime == _undefined
          ? _instance.endTime
          : (endTime as DateTime?),
      addTime: addTime == _undefined || addTime == null
          ? _instance.addTime
          : (addTime as DateTime),
      error: error == _undefined ? _instance.error : (error as String?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$AdminJob<TRes>
    implements CopyWith$Fragment$AdminJob<TRes> {
  _CopyWithStubImpl$Fragment$AdminJob(this._res);

  TRes _res;

  call({
    String? id,
    Enum$JobStatus? status,
    List<String>? subTasks,
    String? description,
    double? progress,
    DateTime? startTime,
    DateTime? endTime,
    DateTime? addTime,
    String? error,
    String? $__typename,
  }) => _res;
}

const fragmentDefinitionAdminJob = FragmentDefinitionNode(
  name: NameNode(value: 'AdminJob'),
  typeCondition: TypeConditionNode(
    on: NamedTypeNode(name: NameNode(value: 'Job'), isNonNull: false),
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
        name: NameNode(value: 'startTime'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'endTime'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'addTime'),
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
);
const documentNodeFragmentAdminJob = DocumentNode(
  definitions: [fragmentDefinitionAdminJob],
);

extension ClientExtension$Fragment$AdminJob on graphql.GraphQLClient {
  void writeFragment$AdminJob({
    required Fragment$AdminJob data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'AdminJob',
        document: documentNodeFragmentAdminJob,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$AdminJob? readFragment$AdminJob({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'AdminJob',
          document: documentNodeFragmentAdminJob,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$AdminJob.fromJson(result);
  }
}

class Fragment$AdminLogEntry {
  Fragment$AdminLogEntry({
    required this.time,
    required this.level,
    required this.message,
    this.$__typename = 'LogEntry',
  });

  factory Fragment$AdminLogEntry.fromJson(Map<String, dynamic> json) {
    final l$time = json['time'];
    final l$level = json['level'];
    final l$message = json['message'];
    final l$$__typename = json['__typename'];
    return Fragment$AdminLogEntry(
      time: timeFromJson(l$time),
      level: fromJson$Enum$LogLevel((l$level as String)),
      message: (l$message as String),
      $__typename: (l$$__typename as String),
    );
  }

  final DateTime time;

  final Enum$LogLevel level;

  final String message;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$time = time;
    _resultData['time'] = timeToJson(l$time);
    final l$level = level;
    _resultData['level'] = toJson$Enum$LogLevel(l$level);
    final l$message = message;
    _resultData['message'] = l$message;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$time = time;
    final l$level = level;
    final l$message = message;
    final l$$__typename = $__typename;
    return Object.hashAll([l$time, l$level, l$message, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$AdminLogEntry || runtimeType != other.runtimeType) {
      return false;
    }
    final l$time = time;
    final lOther$time = other.time;
    if (l$time != lOther$time) {
      return false;
    }
    final l$level = level;
    final lOther$level = other.level;
    if (l$level != lOther$level) {
      return false;
    }
    final l$message = message;
    final lOther$message = other.message;
    if (l$message != lOther$message) {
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

extension UtilityExtension$Fragment$AdminLogEntry on Fragment$AdminLogEntry {
  CopyWith$Fragment$AdminLogEntry<Fragment$AdminLogEntry> get copyWith =>
      CopyWith$Fragment$AdminLogEntry(this, (i) => i);
}

abstract class CopyWith$Fragment$AdminLogEntry<TRes> {
  factory CopyWith$Fragment$AdminLogEntry(
    Fragment$AdminLogEntry instance,
    TRes Function(Fragment$AdminLogEntry) then,
  ) = _CopyWithImpl$Fragment$AdminLogEntry;

  factory CopyWith$Fragment$AdminLogEntry.stub(TRes res) =
      _CopyWithStubImpl$Fragment$AdminLogEntry;

  TRes call({
    DateTime? time,
    Enum$LogLevel? level,
    String? message,
    String? $__typename,
  });
}

class _CopyWithImpl$Fragment$AdminLogEntry<TRes>
    implements CopyWith$Fragment$AdminLogEntry<TRes> {
  _CopyWithImpl$Fragment$AdminLogEntry(this._instance, this._then);

  final Fragment$AdminLogEntry _instance;

  final TRes Function(Fragment$AdminLogEntry) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? time = _undefined,
    Object? level = _undefined,
    Object? message = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment$AdminLogEntry(
      time: time == _undefined || time == null
          ? _instance.time
          : (time as DateTime),
      level: level == _undefined || level == null
          ? _instance.level
          : (level as Enum$LogLevel),
      message: message == _undefined || message == null
          ? _instance.message
          : (message as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Fragment$AdminLogEntry<TRes>
    implements CopyWith$Fragment$AdminLogEntry<TRes> {
  _CopyWithStubImpl$Fragment$AdminLogEntry(this._res);

  TRes _res;

  call({
    DateTime? time,
    Enum$LogLevel? level,
    String? message,
    String? $__typename,
  }) => _res;
}

const fragmentDefinitionAdminLogEntry = FragmentDefinitionNode(
  name: NameNode(value: 'AdminLogEntry'),
  typeCondition: TypeConditionNode(
    on: NamedTypeNode(name: NameNode(value: 'LogEntry'), isNonNull: false),
  ),
  directives: [],
  selectionSet: SelectionSetNode(
    selections: [
      FieldNode(
        name: NameNode(value: 'time'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'level'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'message'),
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
const documentNodeFragmentAdminLogEntry = DocumentNode(
  definitions: [fragmentDefinitionAdminLogEntry],
);

extension ClientExtension$Fragment$AdminLogEntry on graphql.GraphQLClient {
  void writeFragment$AdminLogEntry({
    required Fragment$AdminLogEntry data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'AdminLogEntry',
        document: documentNodeFragmentAdminLogEntry,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$AdminLogEntry? readFragment$AdminLogEntry({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'AdminLogEntry',
          document: documentNodeFragmentAdminLogEntry,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$AdminLogEntry.fromJson(result);
  }
}

class Query$AdminJobQueue {
  Query$AdminJobQueue({this.jobQueue, this.$__typename = 'Query'});

  factory Query$AdminJobQueue.fromJson(Map<String, dynamic> json) {
    final l$jobQueue = json['jobQueue'];
    final l$$__typename = json['__typename'];
    return Query$AdminJobQueue(
      jobQueue: (l$jobQueue as List<dynamic>?)
          ?.map((e) => Fragment$AdminJob.fromJson((e as Map<String, dynamic>)))
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Fragment$AdminJob>? jobQueue;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$jobQueue = jobQueue;
    _resultData['jobQueue'] = l$jobQueue?.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$jobQueue = jobQueue;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$jobQueue == null ? null : Object.hashAll(l$jobQueue.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$AdminJobQueue || runtimeType != other.runtimeType) {
      return false;
    }
    final l$jobQueue = jobQueue;
    final lOther$jobQueue = other.jobQueue;
    if (l$jobQueue != null && lOther$jobQueue != null) {
      if (l$jobQueue.length != lOther$jobQueue.length) {
        return false;
      }
      for (int i = 0; i < l$jobQueue.length; i++) {
        final l$jobQueue$entry = l$jobQueue[i];
        final lOther$jobQueue$entry = lOther$jobQueue[i];
        if (l$jobQueue$entry != lOther$jobQueue$entry) {
          return false;
        }
      }
    } else if (l$jobQueue != lOther$jobQueue) {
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

extension UtilityExtension$Query$AdminJobQueue on Query$AdminJobQueue {
  CopyWith$Query$AdminJobQueue<Query$AdminJobQueue> get copyWith =>
      CopyWith$Query$AdminJobQueue(this, (i) => i);
}

abstract class CopyWith$Query$AdminJobQueue<TRes> {
  factory CopyWith$Query$AdminJobQueue(
    Query$AdminJobQueue instance,
    TRes Function(Query$AdminJobQueue) then,
  ) = _CopyWithImpl$Query$AdminJobQueue;

  factory CopyWith$Query$AdminJobQueue.stub(TRes res) =
      _CopyWithStubImpl$Query$AdminJobQueue;

  TRes call({List<Fragment$AdminJob>? jobQueue, String? $__typename});
  TRes jobQueue(
    Iterable<Fragment$AdminJob>? Function(
      Iterable<CopyWith$Fragment$AdminJob<Fragment$AdminJob>>?,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$AdminJobQueue<TRes>
    implements CopyWith$Query$AdminJobQueue<TRes> {
  _CopyWithImpl$Query$AdminJobQueue(this._instance, this._then);

  final Query$AdminJobQueue _instance;

  final TRes Function(Query$AdminJobQueue) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? jobQueue = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$AdminJobQueue(
      jobQueue: jobQueue == _undefined
          ? _instance.jobQueue
          : (jobQueue as List<Fragment$AdminJob>?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes jobQueue(
    Iterable<Fragment$AdminJob>? Function(
      Iterable<CopyWith$Fragment$AdminJob<Fragment$AdminJob>>?,
    )
    _fn,
  ) => call(
    jobQueue: _fn(
      _instance.jobQueue?.map((e) => CopyWith$Fragment$AdminJob(e, (i) => i)),
    )?.toList(),
  );
}

class _CopyWithStubImpl$Query$AdminJobQueue<TRes>
    implements CopyWith$Query$AdminJobQueue<TRes> {
  _CopyWithStubImpl$Query$AdminJobQueue(this._res);

  TRes _res;

  call({List<Fragment$AdminJob>? jobQueue, String? $__typename}) => _res;

  jobQueue(_fn) => _res;
}

const documentNodeQueryAdminJobQueue = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'AdminJobQueue'),
      variableDefinitions: [],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'jobQueue'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FragmentSpreadNode(
                  name: NameNode(value: 'AdminJob'),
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
    fragmentDefinitionAdminJob,
  ],
);
Query$AdminJobQueue _parserFn$Query$AdminJobQueue(Map<String, dynamic> data) =>
    Query$AdminJobQueue.fromJson(data);
typedef OnQueryComplete$Query$AdminJobQueue = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$AdminJobQueue?,
);

class Options$Query$AdminJobQueue
    extends graphql.QueryOptions<Query$AdminJobQueue> {
  Options$Query$AdminJobQueue({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$AdminJobQueue? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$AdminJobQueue? onComplete,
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
                 data == null ? null : _parserFn$Query$AdminJobQueue(data),
               ),
         onError: onError,
         document: documentNodeQueryAdminJobQueue,
         parserFn: _parserFn$Query$AdminJobQueue,
       );

  final OnQueryComplete$Query$AdminJobQueue? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$AdminJobQueue
    extends graphql.WatchQueryOptions<Query$AdminJobQueue> {
  WatchOptions$Query$AdminJobQueue({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$AdminJobQueue? typedOptimisticResult,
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
         document: documentNodeQueryAdminJobQueue,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$AdminJobQueue,
       );
}

class FetchMoreOptions$Query$AdminJobQueue extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$AdminJobQueue({
    required graphql.UpdateQuery updateQuery,
  }) : super(
         updateQuery: updateQuery,
         document: documentNodeQueryAdminJobQueue,
       );
}

extension ClientExtension$Query$AdminJobQueue on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$AdminJobQueue>> query$AdminJobQueue([
    Options$Query$AdminJobQueue? options,
  ]) async => await this.query(options ?? Options$Query$AdminJobQueue());

  graphql.ObservableQuery<Query$AdminJobQueue> watchQuery$AdminJobQueue([
    WatchOptions$Query$AdminJobQueue? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$AdminJobQueue());

  void writeQuery$AdminJobQueue({
    required Query$AdminJobQueue data,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryAdminJobQueue),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$AdminJobQueue? readQuery$AdminJobQueue({bool optimistic = true}) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryAdminJobQueue),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$AdminJobQueue.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$AdminJobQueue> useQuery$AdminJobQueue([
  Options$Query$AdminJobQueue? options,
]) => graphql_flutter.useQuery(options ?? Options$Query$AdminJobQueue());
graphql.ObservableQuery<Query$AdminJobQueue> useWatchQuery$AdminJobQueue([
  WatchOptions$Query$AdminJobQueue? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$AdminJobQueue(),
);

class Query$AdminJobQueue$Widget
    extends graphql_flutter.Query<Query$AdminJobQueue> {
  Query$AdminJobQueue$Widget({
    widgets.Key? key,
    Options$Query$AdminJobQueue? options,
    required graphql_flutter.QueryBuilder<Query$AdminJobQueue> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$AdminJobQueue(),
         builder: builder,
       );
}

class Variables$Query$AdminFindJob {
  factory Variables$Query$AdminFindJob({required String id}) =>
      Variables$Query$AdminFindJob._({r'id': id});

  Variables$Query$AdminFindJob._(this._$data);

  factory Variables$Query$AdminFindJob.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    return Variables$Query$AdminFindJob._(result$data);
  }

  Map<String, dynamic> _$data;

  String get id => (_$data['id'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = l$id;
    return result$data;
  }

  CopyWith$Variables$Query$AdminFindJob<Variables$Query$AdminFindJob>
  get copyWith => CopyWith$Variables$Query$AdminFindJob(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$AdminFindJob ||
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

abstract class CopyWith$Variables$Query$AdminFindJob<TRes> {
  factory CopyWith$Variables$Query$AdminFindJob(
    Variables$Query$AdminFindJob instance,
    TRes Function(Variables$Query$AdminFindJob) then,
  ) = _CopyWithImpl$Variables$Query$AdminFindJob;

  factory CopyWith$Variables$Query$AdminFindJob.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$AdminFindJob;

  TRes call({String? id});
}

class _CopyWithImpl$Variables$Query$AdminFindJob<TRes>
    implements CopyWith$Variables$Query$AdminFindJob<TRes> {
  _CopyWithImpl$Variables$Query$AdminFindJob(this._instance, this._then);

  final Variables$Query$AdminFindJob _instance;

  final TRes Function(Variables$Query$AdminFindJob) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined}) => _then(
    Variables$Query$AdminFindJob._({
      ..._instance._$data,
      if (id != _undefined && id != null) 'id': (id as String),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$AdminFindJob<TRes>
    implements CopyWith$Variables$Query$AdminFindJob<TRes> {
  _CopyWithStubImpl$Variables$Query$AdminFindJob(this._res);

  TRes _res;

  call({String? id}) => _res;
}

class Query$AdminFindJob {
  Query$AdminFindJob({this.findJob, this.$__typename = 'Query'});

  factory Query$AdminFindJob.fromJson(Map<String, dynamic> json) {
    final l$findJob = json['findJob'];
    final l$$__typename = json['__typename'];
    return Query$AdminFindJob(
      findJob: l$findJob == null
          ? null
          : Fragment$AdminJob.fromJson((l$findJob as Map<String, dynamic>)),
      $__typename: (l$$__typename as String),
    );
  }

  final Fragment$AdminJob? findJob;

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
    if (other is! Query$AdminFindJob || runtimeType != other.runtimeType) {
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

extension UtilityExtension$Query$AdminFindJob on Query$AdminFindJob {
  CopyWith$Query$AdminFindJob<Query$AdminFindJob> get copyWith =>
      CopyWith$Query$AdminFindJob(this, (i) => i);
}

abstract class CopyWith$Query$AdminFindJob<TRes> {
  factory CopyWith$Query$AdminFindJob(
    Query$AdminFindJob instance,
    TRes Function(Query$AdminFindJob) then,
  ) = _CopyWithImpl$Query$AdminFindJob;

  factory CopyWith$Query$AdminFindJob.stub(TRes res) =
      _CopyWithStubImpl$Query$AdminFindJob;

  TRes call({Fragment$AdminJob? findJob, String? $__typename});
  CopyWith$Fragment$AdminJob<TRes> get findJob;
}

class _CopyWithImpl$Query$AdminFindJob<TRes>
    implements CopyWith$Query$AdminFindJob<TRes> {
  _CopyWithImpl$Query$AdminFindJob(this._instance, this._then);

  final Query$AdminFindJob _instance;

  final TRes Function(Query$AdminFindJob) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? findJob = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$AdminFindJob(
          findJob: findJob == _undefined
              ? _instance.findJob
              : (findJob as Fragment$AdminJob?),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );

  CopyWith$Fragment$AdminJob<TRes> get findJob {
    final local$findJob = _instance.findJob;
    return local$findJob == null
        ? CopyWith$Fragment$AdminJob.stub(_then(_instance))
        : CopyWith$Fragment$AdminJob(local$findJob, (e) => call(findJob: e));
  }
}

class _CopyWithStubImpl$Query$AdminFindJob<TRes>
    implements CopyWith$Query$AdminFindJob<TRes> {
  _CopyWithStubImpl$Query$AdminFindJob(this._res);

  TRes _res;

  call({Fragment$AdminJob? findJob, String? $__typename}) => _res;

  CopyWith$Fragment$AdminJob<TRes> get findJob =>
      CopyWith$Fragment$AdminJob.stub(_res);
}

const documentNodeQueryAdminFindJob = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'AdminFindJob'),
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
                FragmentSpreadNode(
                  name: NameNode(value: 'AdminJob'),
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
    fragmentDefinitionAdminJob,
  ],
);
Query$AdminFindJob _parserFn$Query$AdminFindJob(Map<String, dynamic> data) =>
    Query$AdminFindJob.fromJson(data);
typedef OnQueryComplete$Query$AdminFindJob = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$AdminFindJob?,
);

class Options$Query$AdminFindJob
    extends graphql.QueryOptions<Query$AdminFindJob> {
  Options$Query$AdminFindJob({
    String? operationName,
    required Variables$Query$AdminFindJob variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$AdminFindJob? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$AdminFindJob? onComplete,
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
                 data == null ? null : _parserFn$Query$AdminFindJob(data),
               ),
         onError: onError,
         document: documentNodeQueryAdminFindJob,
         parserFn: _parserFn$Query$AdminFindJob,
       );

  final OnQueryComplete$Query$AdminFindJob? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$AdminFindJob
    extends graphql.WatchQueryOptions<Query$AdminFindJob> {
  WatchOptions$Query$AdminFindJob({
    String? operationName,
    required Variables$Query$AdminFindJob variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$AdminFindJob? typedOptimisticResult,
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
         document: documentNodeQueryAdminFindJob,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$AdminFindJob,
       );
}

class FetchMoreOptions$Query$AdminFindJob extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$AdminFindJob({
    required graphql.UpdateQuery updateQuery,
    required Variables$Query$AdminFindJob variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables.toJson(),
         document: documentNodeQueryAdminFindJob,
       );
}

extension ClientExtension$Query$AdminFindJob on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$AdminFindJob>> query$AdminFindJob(
    Options$Query$AdminFindJob options,
  ) async => await this.query(options);

  graphql.ObservableQuery<Query$AdminFindJob> watchQuery$AdminFindJob(
    WatchOptions$Query$AdminFindJob options,
  ) => this.watchQuery(options);

  void writeQuery$AdminFindJob({
    required Query$AdminFindJob data,
    required Variables$Query$AdminFindJob variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryAdminFindJob),
      variables: variables.toJson(),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$AdminFindJob? readQuery$AdminFindJob({
    required Variables$Query$AdminFindJob variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryAdminFindJob),
        variables: variables.toJson(),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$AdminFindJob.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$AdminFindJob> useQuery$AdminFindJob(
  Options$Query$AdminFindJob options,
) => graphql_flutter.useQuery(options);
graphql.ObservableQuery<Query$AdminFindJob> useWatchQuery$AdminFindJob(
  WatchOptions$Query$AdminFindJob options,
) => graphql_flutter.useWatchQuery(options);

class Query$AdminFindJob$Widget
    extends graphql_flutter.Query<Query$AdminFindJob> {
  Query$AdminFindJob$Widget({
    widgets.Key? key,
    required Options$Query$AdminFindJob options,
    required graphql_flutter.QueryBuilder<Query$AdminFindJob> builder,
  }) : super(key: key, options: options, builder: builder);
}

class Query$AdminLogs {
  Query$AdminLogs({required this.logs, this.$__typename = 'Query'});

  factory Query$AdminLogs.fromJson(Map<String, dynamic> json) {
    final l$logs = json['logs'];
    final l$$__typename = json['__typename'];
    return Query$AdminLogs(
      logs: (l$logs as List<dynamic>)
          .map(
            (e) => Fragment$AdminLogEntry.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Fragment$AdminLogEntry> logs;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$logs = logs;
    _resultData['logs'] = l$logs.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$logs = logs;
    final l$$__typename = $__typename;
    return Object.hashAll([
      Object.hashAll(l$logs.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$AdminLogs || runtimeType != other.runtimeType) {
      return false;
    }
    final l$logs = logs;
    final lOther$logs = other.logs;
    if (l$logs.length != lOther$logs.length) {
      return false;
    }
    for (int i = 0; i < l$logs.length; i++) {
      final l$logs$entry = l$logs[i];
      final lOther$logs$entry = lOther$logs[i];
      if (l$logs$entry != lOther$logs$entry) {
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

extension UtilityExtension$Query$AdminLogs on Query$AdminLogs {
  CopyWith$Query$AdminLogs<Query$AdminLogs> get copyWith =>
      CopyWith$Query$AdminLogs(this, (i) => i);
}

abstract class CopyWith$Query$AdminLogs<TRes> {
  factory CopyWith$Query$AdminLogs(
    Query$AdminLogs instance,
    TRes Function(Query$AdminLogs) then,
  ) = _CopyWithImpl$Query$AdminLogs;

  factory CopyWith$Query$AdminLogs.stub(TRes res) =
      _CopyWithStubImpl$Query$AdminLogs;

  TRes call({List<Fragment$AdminLogEntry>? logs, String? $__typename});
  TRes logs(
    Iterable<Fragment$AdminLogEntry> Function(
      Iterable<CopyWith$Fragment$AdminLogEntry<Fragment$AdminLogEntry>>,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$AdminLogs<TRes>
    implements CopyWith$Query$AdminLogs<TRes> {
  _CopyWithImpl$Query$AdminLogs(this._instance, this._then);

  final Query$AdminLogs _instance;

  final TRes Function(Query$AdminLogs) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? logs = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$AdminLogs(
          logs: logs == _undefined || logs == null
              ? _instance.logs
              : (logs as List<Fragment$AdminLogEntry>),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );

  TRes logs(
    Iterable<Fragment$AdminLogEntry> Function(
      Iterable<CopyWith$Fragment$AdminLogEntry<Fragment$AdminLogEntry>>,
    )
    _fn,
  ) => call(
    logs: _fn(
      _instance.logs.map((e) => CopyWith$Fragment$AdminLogEntry(e, (i) => i)),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$AdminLogs<TRes>
    implements CopyWith$Query$AdminLogs<TRes> {
  _CopyWithStubImpl$Query$AdminLogs(this._res);

  TRes _res;

  call({List<Fragment$AdminLogEntry>? logs, String? $__typename}) => _res;

  logs(_fn) => _res;
}

const documentNodeQueryAdminLogs = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'AdminLogs'),
      variableDefinitions: [],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'logs'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FragmentSpreadNode(
                  name: NameNode(value: 'AdminLogEntry'),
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
    fragmentDefinitionAdminLogEntry,
  ],
);
Query$AdminLogs _parserFn$Query$AdminLogs(Map<String, dynamic> data) =>
    Query$AdminLogs.fromJson(data);
typedef OnQueryComplete$Query$AdminLogs = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$AdminLogs?,
);

class Options$Query$AdminLogs extends graphql.QueryOptions<Query$AdminLogs> {
  Options$Query$AdminLogs({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$AdminLogs? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$AdminLogs? onComplete,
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
                 data == null ? null : _parserFn$Query$AdminLogs(data),
               ),
         onError: onError,
         document: documentNodeQueryAdminLogs,
         parserFn: _parserFn$Query$AdminLogs,
       );

  final OnQueryComplete$Query$AdminLogs? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$AdminLogs
    extends graphql.WatchQueryOptions<Query$AdminLogs> {
  WatchOptions$Query$AdminLogs({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$AdminLogs? typedOptimisticResult,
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
         document: documentNodeQueryAdminLogs,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$AdminLogs,
       );
}

class FetchMoreOptions$Query$AdminLogs extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$AdminLogs({required graphql.UpdateQuery updateQuery})
    : super(updateQuery: updateQuery, document: documentNodeQueryAdminLogs);
}

extension ClientExtension$Query$AdminLogs on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$AdminLogs>> query$AdminLogs([
    Options$Query$AdminLogs? options,
  ]) async => await this.query(options ?? Options$Query$AdminLogs());

  graphql.ObservableQuery<Query$AdminLogs> watchQuery$AdminLogs([
    WatchOptions$Query$AdminLogs? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$AdminLogs());

  void writeQuery$AdminLogs({
    required Query$AdminLogs data,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryAdminLogs),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$AdminLogs? readQuery$AdminLogs({bool optimistic = true}) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryAdminLogs),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$AdminLogs.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$AdminLogs> useQuery$AdminLogs([
  Options$Query$AdminLogs? options,
]) => graphql_flutter.useQuery(options ?? Options$Query$AdminLogs());
graphql.ObservableQuery<Query$AdminLogs> useWatchQuery$AdminLogs([
  WatchOptions$Query$AdminLogs? options,
]) => graphql_flutter.useWatchQuery(options ?? WatchOptions$Query$AdminLogs());

class Query$AdminLogs$Widget extends graphql_flutter.Query<Query$AdminLogs> {
  Query$AdminLogs$Widget({
    widgets.Key? key,
    Options$Query$AdminLogs? options,
    required graphql_flutter.QueryBuilder<Query$AdminLogs> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$AdminLogs(),
         builder: builder,
       );
}

class Query$AdminLatestVersion {
  Query$AdminLatestVersion({
    required this.latestversion,
    this.$__typename = 'Query',
  });

  factory Query$AdminLatestVersion.fromJson(Map<String, dynamic> json) {
    final l$latestversion = json['latestversion'];
    final l$$__typename = json['__typename'];
    return Query$AdminLatestVersion(
      latestversion: Query$AdminLatestVersion$latestversion.fromJson(
        (l$latestversion as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$AdminLatestVersion$latestversion latestversion;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$latestversion = latestversion;
    _resultData['latestversion'] = l$latestversion.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$latestversion = latestversion;
    final l$$__typename = $__typename;
    return Object.hashAll([l$latestversion, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$AdminLatestVersion ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$latestversion = latestversion;
    final lOther$latestversion = other.latestversion;
    if (l$latestversion != lOther$latestversion) {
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

extension UtilityExtension$Query$AdminLatestVersion
    on Query$AdminLatestVersion {
  CopyWith$Query$AdminLatestVersion<Query$AdminLatestVersion> get copyWith =>
      CopyWith$Query$AdminLatestVersion(this, (i) => i);
}

abstract class CopyWith$Query$AdminLatestVersion<TRes> {
  factory CopyWith$Query$AdminLatestVersion(
    Query$AdminLatestVersion instance,
    TRes Function(Query$AdminLatestVersion) then,
  ) = _CopyWithImpl$Query$AdminLatestVersion;

  factory CopyWith$Query$AdminLatestVersion.stub(TRes res) =
      _CopyWithStubImpl$Query$AdminLatestVersion;

  TRes call({
    Query$AdminLatestVersion$latestversion? latestversion,
    String? $__typename,
  });
  CopyWith$Query$AdminLatestVersion$latestversion<TRes> get latestversion;
}

class _CopyWithImpl$Query$AdminLatestVersion<TRes>
    implements CopyWith$Query$AdminLatestVersion<TRes> {
  _CopyWithImpl$Query$AdminLatestVersion(this._instance, this._then);

  final Query$AdminLatestVersion _instance;

  final TRes Function(Query$AdminLatestVersion) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? latestversion = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$AdminLatestVersion(
      latestversion: latestversion == _undefined || latestversion == null
          ? _instance.latestversion
          : (latestversion as Query$AdminLatestVersion$latestversion),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$AdminLatestVersion$latestversion<TRes> get latestversion {
    final local$latestversion = _instance.latestversion;
    return CopyWith$Query$AdminLatestVersion$latestversion(
      local$latestversion,
      (e) => call(latestversion: e),
    );
  }
}

class _CopyWithStubImpl$Query$AdminLatestVersion<TRes>
    implements CopyWith$Query$AdminLatestVersion<TRes> {
  _CopyWithStubImpl$Query$AdminLatestVersion(this._res);

  TRes _res;

  call({
    Query$AdminLatestVersion$latestversion? latestversion,
    String? $__typename,
  }) => _res;

  CopyWith$Query$AdminLatestVersion$latestversion<TRes> get latestversion =>
      CopyWith$Query$AdminLatestVersion$latestversion.stub(_res);
}

const documentNodeQueryAdminLatestVersion = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'AdminLatestVersion'),
      variableDefinitions: [],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'latestversion'),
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
                  name: NameNode(value: 'shorthash'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'release_date'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'url'),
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
Query$AdminLatestVersion _parserFn$Query$AdminLatestVersion(
  Map<String, dynamic> data,
) => Query$AdminLatestVersion.fromJson(data);
typedef OnQueryComplete$Query$AdminLatestVersion = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$AdminLatestVersion?,
);

class Options$Query$AdminLatestVersion
    extends graphql.QueryOptions<Query$AdminLatestVersion> {
  Options$Query$AdminLatestVersion({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$AdminLatestVersion? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$AdminLatestVersion? onComplete,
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
                 data == null ? null : _parserFn$Query$AdminLatestVersion(data),
               ),
         onError: onError,
         document: documentNodeQueryAdminLatestVersion,
         parserFn: _parserFn$Query$AdminLatestVersion,
       );

  final OnQueryComplete$Query$AdminLatestVersion? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$AdminLatestVersion
    extends graphql.WatchQueryOptions<Query$AdminLatestVersion> {
  WatchOptions$Query$AdminLatestVersion({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$AdminLatestVersion? typedOptimisticResult,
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
         document: documentNodeQueryAdminLatestVersion,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$AdminLatestVersion,
       );
}

class FetchMoreOptions$Query$AdminLatestVersion
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$AdminLatestVersion({
    required graphql.UpdateQuery updateQuery,
  }) : super(
         updateQuery: updateQuery,
         document: documentNodeQueryAdminLatestVersion,
       );
}

extension ClientExtension$Query$AdminLatestVersion on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$AdminLatestVersion>>
  query$AdminLatestVersion([Options$Query$AdminLatestVersion? options]) async =>
      await this.query(options ?? Options$Query$AdminLatestVersion());

  graphql.ObservableQuery<Query$AdminLatestVersion>
  watchQuery$AdminLatestVersion([
    WatchOptions$Query$AdminLatestVersion? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$AdminLatestVersion());

  void writeQuery$AdminLatestVersion({
    required Query$AdminLatestVersion data,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(
        document: documentNodeQueryAdminLatestVersion,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$AdminLatestVersion? readQuery$AdminLatestVersion({
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryAdminLatestVersion,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$AdminLatestVersion.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$AdminLatestVersion>
useQuery$AdminLatestVersion([Options$Query$AdminLatestVersion? options]) =>
    graphql_flutter.useQuery(options ?? Options$Query$AdminLatestVersion());
graphql.ObservableQuery<Query$AdminLatestVersion>
useWatchQuery$AdminLatestVersion([
  WatchOptions$Query$AdminLatestVersion? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$AdminLatestVersion(),
);

class Query$AdminLatestVersion$Widget
    extends graphql_flutter.Query<Query$AdminLatestVersion> {
  Query$AdminLatestVersion$Widget({
    widgets.Key? key,
    Options$Query$AdminLatestVersion? options,
    required graphql_flutter.QueryBuilder<Query$AdminLatestVersion> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$AdminLatestVersion(),
         builder: builder,
       );
}

class Query$AdminLatestVersion$latestversion {
  Query$AdminLatestVersion$latestversion({
    required this.version,
    required this.shorthash,
    required this.release_date,
    required this.url,
    this.$__typename = 'LatestVersion',
  });

  factory Query$AdminLatestVersion$latestversion.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$version = json['version'];
    final l$shorthash = json['shorthash'];
    final l$release_date = json['release_date'];
    final l$url = json['url'];
    final l$$__typename = json['__typename'];
    return Query$AdminLatestVersion$latestversion(
      version: (l$version as String),
      shorthash: (l$shorthash as String),
      release_date: (l$release_date as String),
      url: (l$url as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String version;

  final String shorthash;

  final String release_date;

  final String url;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$version = version;
    _resultData['version'] = l$version;
    final l$shorthash = shorthash;
    _resultData['shorthash'] = l$shorthash;
    final l$release_date = release_date;
    _resultData['release_date'] = l$release_date;
    final l$url = url;
    _resultData['url'] = l$url;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$version = version;
    final l$shorthash = shorthash;
    final l$release_date = release_date;
    final l$url = url;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$version,
      l$shorthash,
      l$release_date,
      l$url,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$AdminLatestVersion$latestversion ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$version = version;
    final lOther$version = other.version;
    if (l$version != lOther$version) {
      return false;
    }
    final l$shorthash = shorthash;
    final lOther$shorthash = other.shorthash;
    if (l$shorthash != lOther$shorthash) {
      return false;
    }
    final l$release_date = release_date;
    final lOther$release_date = other.release_date;
    if (l$release_date != lOther$release_date) {
      return false;
    }
    final l$url = url;
    final lOther$url = other.url;
    if (l$url != lOther$url) {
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

extension UtilityExtension$Query$AdminLatestVersion$latestversion
    on Query$AdminLatestVersion$latestversion {
  CopyWith$Query$AdminLatestVersion$latestversion<
    Query$AdminLatestVersion$latestversion
  >
  get copyWith =>
      CopyWith$Query$AdminLatestVersion$latestversion(this, (i) => i);
}

abstract class CopyWith$Query$AdminLatestVersion$latestversion<TRes> {
  factory CopyWith$Query$AdminLatestVersion$latestversion(
    Query$AdminLatestVersion$latestversion instance,
    TRes Function(Query$AdminLatestVersion$latestversion) then,
  ) = _CopyWithImpl$Query$AdminLatestVersion$latestversion;

  factory CopyWith$Query$AdminLatestVersion$latestversion.stub(TRes res) =
      _CopyWithStubImpl$Query$AdminLatestVersion$latestversion;

  TRes call({
    String? version,
    String? shorthash,
    String? release_date,
    String? url,
    String? $__typename,
  });
}

class _CopyWithImpl$Query$AdminLatestVersion$latestversion<TRes>
    implements CopyWith$Query$AdminLatestVersion$latestversion<TRes> {
  _CopyWithImpl$Query$AdminLatestVersion$latestversion(
    this._instance,
    this._then,
  );

  final Query$AdminLatestVersion$latestversion _instance;

  final TRes Function(Query$AdminLatestVersion$latestversion) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? version = _undefined,
    Object? shorthash = _undefined,
    Object? release_date = _undefined,
    Object? url = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$AdminLatestVersion$latestversion(
      version: version == _undefined || version == null
          ? _instance.version
          : (version as String),
      shorthash: shorthash == _undefined || shorthash == null
          ? _instance.shorthash
          : (shorthash as String),
      release_date: release_date == _undefined || release_date == null
          ? _instance.release_date
          : (release_date as String),
      url: url == _undefined || url == null ? _instance.url : (url as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$AdminLatestVersion$latestversion<TRes>
    implements CopyWith$Query$AdminLatestVersion$latestversion<TRes> {
  _CopyWithStubImpl$Query$AdminLatestVersion$latestversion(this._res);

  TRes _res;

  call({
    String? version,
    String? shorthash,
    String? release_date,
    String? url,
    String? $__typename,
  }) => _res;
}

class Subscription$AdminJobsSubscribe {
  Subscription$AdminJobsSubscribe({required this.jobsSubscribe});

  factory Subscription$AdminJobsSubscribe.fromJson(Map<String, dynamic> json) {
    final l$jobsSubscribe = json['jobsSubscribe'];
    return Subscription$AdminJobsSubscribe(
      jobsSubscribe: Subscription$AdminJobsSubscribe$jobsSubscribe.fromJson(
        (l$jobsSubscribe as Map<String, dynamic>),
      ),
    );
  }

  final Subscription$AdminJobsSubscribe$jobsSubscribe jobsSubscribe;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$jobsSubscribe = jobsSubscribe;
    _resultData['jobsSubscribe'] = l$jobsSubscribe.toJson();
    return _resultData;
  }

  @override
  int get hashCode {
    final l$jobsSubscribe = jobsSubscribe;
    return Object.hashAll([l$jobsSubscribe]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Subscription$AdminJobsSubscribe ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$jobsSubscribe = jobsSubscribe;
    final lOther$jobsSubscribe = other.jobsSubscribe;
    if (l$jobsSubscribe != lOther$jobsSubscribe) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Subscription$AdminJobsSubscribe
    on Subscription$AdminJobsSubscribe {
  CopyWith$Subscription$AdminJobsSubscribe<Subscription$AdminJobsSubscribe>
  get copyWith => CopyWith$Subscription$AdminJobsSubscribe(this, (i) => i);
}

abstract class CopyWith$Subscription$AdminJobsSubscribe<TRes> {
  factory CopyWith$Subscription$AdminJobsSubscribe(
    Subscription$AdminJobsSubscribe instance,
    TRes Function(Subscription$AdminJobsSubscribe) then,
  ) = _CopyWithImpl$Subscription$AdminJobsSubscribe;

  factory CopyWith$Subscription$AdminJobsSubscribe.stub(TRes res) =
      _CopyWithStubImpl$Subscription$AdminJobsSubscribe;

  TRes call({Subscription$AdminJobsSubscribe$jobsSubscribe? jobsSubscribe});
  CopyWith$Subscription$AdminJobsSubscribe$jobsSubscribe<TRes>
  get jobsSubscribe;
}

class _CopyWithImpl$Subscription$AdminJobsSubscribe<TRes>
    implements CopyWith$Subscription$AdminJobsSubscribe<TRes> {
  _CopyWithImpl$Subscription$AdminJobsSubscribe(this._instance, this._then);

  final Subscription$AdminJobsSubscribe _instance;

  final TRes Function(Subscription$AdminJobsSubscribe) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? jobsSubscribe = _undefined}) => _then(
    Subscription$AdminJobsSubscribe(
      jobsSubscribe: jobsSubscribe == _undefined || jobsSubscribe == null
          ? _instance.jobsSubscribe
          : (jobsSubscribe as Subscription$AdminJobsSubscribe$jobsSubscribe),
    ),
  );

  CopyWith$Subscription$AdminJobsSubscribe$jobsSubscribe<TRes>
  get jobsSubscribe {
    final local$jobsSubscribe = _instance.jobsSubscribe;
    return CopyWith$Subscription$AdminJobsSubscribe$jobsSubscribe(
      local$jobsSubscribe,
      (e) => call(jobsSubscribe: e),
    );
  }
}

class _CopyWithStubImpl$Subscription$AdminJobsSubscribe<TRes>
    implements CopyWith$Subscription$AdminJobsSubscribe<TRes> {
  _CopyWithStubImpl$Subscription$AdminJobsSubscribe(this._res);

  TRes _res;

  call({Subscription$AdminJobsSubscribe$jobsSubscribe? jobsSubscribe}) => _res;

  CopyWith$Subscription$AdminJobsSubscribe$jobsSubscribe<TRes>
  get jobsSubscribe =>
      CopyWith$Subscription$AdminJobsSubscribe$jobsSubscribe.stub(_res);
}

const documentNodeSubscriptionAdminJobsSubscribe = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.subscription,
      name: NameNode(value: 'AdminJobsSubscribe'),
      variableDefinitions: [],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'jobsSubscribe'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'type'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'job'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FragmentSpreadNode(
                        name: NameNode(value: 'AdminJob'),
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
        ],
      ),
    ),
    fragmentDefinitionAdminJob,
  ],
);
Subscription$AdminJobsSubscribe _parserFn$Subscription$AdminJobsSubscribe(
  Map<String, dynamic> data,
) => Subscription$AdminJobsSubscribe.fromJson(data);

class Options$Subscription$AdminJobsSubscribe
    extends graphql.SubscriptionOptions<Subscription$AdminJobsSubscribe> {
  Options$Subscription$AdminJobsSubscribe({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Subscription$AdminJobsSubscribe? typedOptimisticResult,
    graphql.Context? context,
  }) : super(
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeSubscriptionAdminJobsSubscribe,
         parserFn: _parserFn$Subscription$AdminJobsSubscribe,
       );
}

class WatchOptions$Subscription$AdminJobsSubscribe
    extends graphql.WatchQueryOptions<Subscription$AdminJobsSubscribe> {
  WatchOptions$Subscription$AdminJobsSubscribe({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Subscription$AdminJobsSubscribe? typedOptimisticResult,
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
         document: documentNodeSubscriptionAdminJobsSubscribe,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Subscription$AdminJobsSubscribe,
       );
}

class FetchMoreOptions$Subscription$AdminJobsSubscribe
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Subscription$AdminJobsSubscribe({
    required graphql.UpdateQuery updateQuery,
  }) : super(
         updateQuery: updateQuery,
         document: documentNodeSubscriptionAdminJobsSubscribe,
       );
}

extension ClientExtension$Subscription$AdminJobsSubscribe
    on graphql.GraphQLClient {
  Stream<graphql.QueryResult<Subscription$AdminJobsSubscribe>>
  subscribe$AdminJobsSubscribe([
    Options$Subscription$AdminJobsSubscribe? options,
  ]) => this.subscribe(options ?? Options$Subscription$AdminJobsSubscribe());

  graphql.ObservableQuery<Subscription$AdminJobsSubscribe>
  watchSubscription$AdminJobsSubscribe([
    WatchOptions$Subscription$AdminJobsSubscribe? options,
  ]) => this.watchQuery(
    options ?? WatchOptions$Subscription$AdminJobsSubscribe(),
  );
}

graphql.QueryResult<Subscription$AdminJobsSubscribe>
useSubscription$AdminJobsSubscribe(
  Options$Subscription$AdminJobsSubscribe options,
) => graphql_flutter.useSubscription(options);

class Subscription$AdminJobsSubscribe$Widget
    extends graphql_flutter.Subscription<Subscription$AdminJobsSubscribe> {
  Subscription$AdminJobsSubscribe$Widget({
    widgets.Key? key,
    Options$Subscription$AdminJobsSubscribe? options,
    required graphql_flutter.SubscriptionBuilder<
      Subscription$AdminJobsSubscribe
    >
    builder,
    graphql_flutter.OnSubscriptionResult<Subscription$AdminJobsSubscribe>?
    onSubscriptionResult,
  }) : super(
         key: key,
         options: options ?? Options$Subscription$AdminJobsSubscribe(),
         builder: builder,
         onSubscriptionResult: onSubscriptionResult,
       );
}

class Subscription$AdminJobsSubscribe$jobsSubscribe {
  Subscription$AdminJobsSubscribe$jobsSubscribe({
    required this.type,
    required this.job,
    this.$__typename = 'JobStatusUpdate',
  });

  factory Subscription$AdminJobsSubscribe$jobsSubscribe.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$type = json['type'];
    final l$job = json['job'];
    final l$$__typename = json['__typename'];
    return Subscription$AdminJobsSubscribe$jobsSubscribe(
      type: fromJson$Enum$JobStatusUpdateType((l$type as String)),
      job: Fragment$AdminJob.fromJson((l$job as Map<String, dynamic>)),
      $__typename: (l$$__typename as String),
    );
  }

  final Enum$JobStatusUpdateType type;

  final Fragment$AdminJob job;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$type = type;
    _resultData['type'] = toJson$Enum$JobStatusUpdateType(l$type);
    final l$job = job;
    _resultData['job'] = l$job.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$type = type;
    final l$job = job;
    final l$$__typename = $__typename;
    return Object.hashAll([l$type, l$job, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Subscription$AdminJobsSubscribe$jobsSubscribe ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$type = type;
    final lOther$type = other.type;
    if (l$type != lOther$type) {
      return false;
    }
    final l$job = job;
    final lOther$job = other.job;
    if (l$job != lOther$job) {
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

extension UtilityExtension$Subscription$AdminJobsSubscribe$jobsSubscribe
    on Subscription$AdminJobsSubscribe$jobsSubscribe {
  CopyWith$Subscription$AdminJobsSubscribe$jobsSubscribe<
    Subscription$AdminJobsSubscribe$jobsSubscribe
  >
  get copyWith =>
      CopyWith$Subscription$AdminJobsSubscribe$jobsSubscribe(this, (i) => i);
}

abstract class CopyWith$Subscription$AdminJobsSubscribe$jobsSubscribe<TRes> {
  factory CopyWith$Subscription$AdminJobsSubscribe$jobsSubscribe(
    Subscription$AdminJobsSubscribe$jobsSubscribe instance,
    TRes Function(Subscription$AdminJobsSubscribe$jobsSubscribe) then,
  ) = _CopyWithImpl$Subscription$AdminJobsSubscribe$jobsSubscribe;

  factory CopyWith$Subscription$AdminJobsSubscribe$jobsSubscribe.stub(
    TRes res,
  ) = _CopyWithStubImpl$Subscription$AdminJobsSubscribe$jobsSubscribe;

  TRes call({
    Enum$JobStatusUpdateType? type,
    Fragment$AdminJob? job,
    String? $__typename,
  });
  CopyWith$Fragment$AdminJob<TRes> get job;
}

class _CopyWithImpl$Subscription$AdminJobsSubscribe$jobsSubscribe<TRes>
    implements CopyWith$Subscription$AdminJobsSubscribe$jobsSubscribe<TRes> {
  _CopyWithImpl$Subscription$AdminJobsSubscribe$jobsSubscribe(
    this._instance,
    this._then,
  );

  final Subscription$AdminJobsSubscribe$jobsSubscribe _instance;

  final TRes Function(Subscription$AdminJobsSubscribe$jobsSubscribe) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? type = _undefined,
    Object? job = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Subscription$AdminJobsSubscribe$jobsSubscribe(
      type: type == _undefined || type == null
          ? _instance.type
          : (type as Enum$JobStatusUpdateType),
      job: job == _undefined || job == null
          ? _instance.job
          : (job as Fragment$AdminJob),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Fragment$AdminJob<TRes> get job {
    final local$job = _instance.job;
    return CopyWith$Fragment$AdminJob(local$job, (e) => call(job: e));
  }
}

class _CopyWithStubImpl$Subscription$AdminJobsSubscribe$jobsSubscribe<TRes>
    implements CopyWith$Subscription$AdminJobsSubscribe$jobsSubscribe<TRes> {
  _CopyWithStubImpl$Subscription$AdminJobsSubscribe$jobsSubscribe(this._res);

  TRes _res;

  call({
    Enum$JobStatusUpdateType? type,
    Fragment$AdminJob? job,
    String? $__typename,
  }) => _res;

  CopyWith$Fragment$AdminJob<TRes> get job =>
      CopyWith$Fragment$AdminJob.stub(_res);
}

class Subscription$AdminLoggingSubscribe {
  Subscription$AdminLoggingSubscribe({required this.loggingSubscribe});

  factory Subscription$AdminLoggingSubscribe.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$loggingSubscribe = json['loggingSubscribe'];
    return Subscription$AdminLoggingSubscribe(
      loggingSubscribe: (l$loggingSubscribe as List<dynamic>)
          .map(
            (e) => Fragment$AdminLogEntry.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
    );
  }

  final List<Fragment$AdminLogEntry> loggingSubscribe;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$loggingSubscribe = loggingSubscribe;
    _resultData['loggingSubscribe'] = l$loggingSubscribe
        .map((e) => e.toJson())
        .toList();
    return _resultData;
  }

  @override
  int get hashCode {
    final l$loggingSubscribe = loggingSubscribe;
    return Object.hashAll([Object.hashAll(l$loggingSubscribe.map((v) => v))]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Subscription$AdminLoggingSubscribe ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$loggingSubscribe = loggingSubscribe;
    final lOther$loggingSubscribe = other.loggingSubscribe;
    if (l$loggingSubscribe.length != lOther$loggingSubscribe.length) {
      return false;
    }
    for (int i = 0; i < l$loggingSubscribe.length; i++) {
      final l$loggingSubscribe$entry = l$loggingSubscribe[i];
      final lOther$loggingSubscribe$entry = lOther$loggingSubscribe[i];
      if (l$loggingSubscribe$entry != lOther$loggingSubscribe$entry) {
        return false;
      }
    }
    return true;
  }
}

extension UtilityExtension$Subscription$AdminLoggingSubscribe
    on Subscription$AdminLoggingSubscribe {
  CopyWith$Subscription$AdminLoggingSubscribe<
    Subscription$AdminLoggingSubscribe
  >
  get copyWith => CopyWith$Subscription$AdminLoggingSubscribe(this, (i) => i);
}

abstract class CopyWith$Subscription$AdminLoggingSubscribe<TRes> {
  factory CopyWith$Subscription$AdminLoggingSubscribe(
    Subscription$AdminLoggingSubscribe instance,
    TRes Function(Subscription$AdminLoggingSubscribe) then,
  ) = _CopyWithImpl$Subscription$AdminLoggingSubscribe;

  factory CopyWith$Subscription$AdminLoggingSubscribe.stub(TRes res) =
      _CopyWithStubImpl$Subscription$AdminLoggingSubscribe;

  TRes call({List<Fragment$AdminLogEntry>? loggingSubscribe});
  TRes loggingSubscribe(
    Iterable<Fragment$AdminLogEntry> Function(
      Iterable<CopyWith$Fragment$AdminLogEntry<Fragment$AdminLogEntry>>,
    )
    _fn,
  );
}

class _CopyWithImpl$Subscription$AdminLoggingSubscribe<TRes>
    implements CopyWith$Subscription$AdminLoggingSubscribe<TRes> {
  _CopyWithImpl$Subscription$AdminLoggingSubscribe(this._instance, this._then);

  final Subscription$AdminLoggingSubscribe _instance;

  final TRes Function(Subscription$AdminLoggingSubscribe) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? loggingSubscribe = _undefined}) => _then(
    Subscription$AdminLoggingSubscribe(
      loggingSubscribe:
          loggingSubscribe == _undefined || loggingSubscribe == null
          ? _instance.loggingSubscribe
          : (loggingSubscribe as List<Fragment$AdminLogEntry>),
    ),
  );

  TRes loggingSubscribe(
    Iterable<Fragment$AdminLogEntry> Function(
      Iterable<CopyWith$Fragment$AdminLogEntry<Fragment$AdminLogEntry>>,
    )
    _fn,
  ) => call(
    loggingSubscribe: _fn(
      _instance.loggingSubscribe.map(
        (e) => CopyWith$Fragment$AdminLogEntry(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Subscription$AdminLoggingSubscribe<TRes>
    implements CopyWith$Subscription$AdminLoggingSubscribe<TRes> {
  _CopyWithStubImpl$Subscription$AdminLoggingSubscribe(this._res);

  TRes _res;

  call({List<Fragment$AdminLogEntry>? loggingSubscribe}) => _res;

  loggingSubscribe(_fn) => _res;
}

const documentNodeSubscriptionAdminLoggingSubscribe = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.subscription,
      name: NameNode(value: 'AdminLoggingSubscribe'),
      variableDefinitions: [],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'loggingSubscribe'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FragmentSpreadNode(
                  name: NameNode(value: 'AdminLogEntry'),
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
        ],
      ),
    ),
    fragmentDefinitionAdminLogEntry,
  ],
);
Subscription$AdminLoggingSubscribe _parserFn$Subscription$AdminLoggingSubscribe(
  Map<String, dynamic> data,
) => Subscription$AdminLoggingSubscribe.fromJson(data);

class Options$Subscription$AdminLoggingSubscribe
    extends graphql.SubscriptionOptions<Subscription$AdminLoggingSubscribe> {
  Options$Subscription$AdminLoggingSubscribe({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Subscription$AdminLoggingSubscribe? typedOptimisticResult,
    graphql.Context? context,
  }) : super(
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeSubscriptionAdminLoggingSubscribe,
         parserFn: _parserFn$Subscription$AdminLoggingSubscribe,
       );
}

class WatchOptions$Subscription$AdminLoggingSubscribe
    extends graphql.WatchQueryOptions<Subscription$AdminLoggingSubscribe> {
  WatchOptions$Subscription$AdminLoggingSubscribe({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Subscription$AdminLoggingSubscribe? typedOptimisticResult,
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
         document: documentNodeSubscriptionAdminLoggingSubscribe,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Subscription$AdminLoggingSubscribe,
       );
}

class FetchMoreOptions$Subscription$AdminLoggingSubscribe
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Subscription$AdminLoggingSubscribe({
    required graphql.UpdateQuery updateQuery,
  }) : super(
         updateQuery: updateQuery,
         document: documentNodeSubscriptionAdminLoggingSubscribe,
       );
}

extension ClientExtension$Subscription$AdminLoggingSubscribe
    on graphql.GraphQLClient {
  Stream<graphql.QueryResult<Subscription$AdminLoggingSubscribe>>
  subscribe$AdminLoggingSubscribe([
    Options$Subscription$AdminLoggingSubscribe? options,
  ]) => this.subscribe(options ?? Options$Subscription$AdminLoggingSubscribe());

  graphql.ObservableQuery<Subscription$AdminLoggingSubscribe>
  watchSubscription$AdminLoggingSubscribe([
    WatchOptions$Subscription$AdminLoggingSubscribe? options,
  ]) => this.watchQuery(
    options ?? WatchOptions$Subscription$AdminLoggingSubscribe(),
  );
}

graphql.QueryResult<Subscription$AdminLoggingSubscribe>
useSubscription$AdminLoggingSubscribe(
  Options$Subscription$AdminLoggingSubscribe options,
) => graphql_flutter.useSubscription(options);

class Subscription$AdminLoggingSubscribe$Widget
    extends graphql_flutter.Subscription<Subscription$AdminLoggingSubscribe> {
  Subscription$AdminLoggingSubscribe$Widget({
    widgets.Key? key,
    Options$Subscription$AdminLoggingSubscribe? options,
    required graphql_flutter.SubscriptionBuilder<
      Subscription$AdminLoggingSubscribe
    >
    builder,
    graphql_flutter.OnSubscriptionResult<Subscription$AdminLoggingSubscribe>?
    onSubscriptionResult,
  }) : super(
         key: key,
         options: options ?? Options$Subscription$AdminLoggingSubscribe(),
         builder: builder,
         onSubscriptionResult: onSubscriptionResult,
       );
}
