import '../../schema/types/config.graphql.dart';
import '../../schema/types/filters.graphql.dart';
import '../../schema/types/metadata.graphql.dart';

import 'dart:async';

import 'package:champ/data/graphql/scalars.dart';
import 'package:flutter/widgets.dart' as widgets;
import 'package:gql/ast.dart';
import 'package:graphql/client.dart' as graphql;
import 'package:graphql_flutter/graphql_flutter.dart' as graphql_flutter;

class Query$TasksConfiguration {
  Query$TasksConfiguration({
    required this.configuration,
    this.$__typename = 'Query',
  });

  factory Query$TasksConfiguration.fromJson(Map<String, dynamic> json) {
    final l$configuration = json['configuration'];
    final l$$__typename = json['__typename'];
    return Query$TasksConfiguration(
      configuration: Query$TasksConfiguration$configuration.fromJson(
        (l$configuration as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$TasksConfiguration$configuration configuration;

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
    if (other is! Query$TasksConfiguration ||
        runtimeType != other.runtimeType) {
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

extension UtilityExtension$Query$TasksConfiguration
    on Query$TasksConfiguration {
  CopyWith$Query$TasksConfiguration<Query$TasksConfiguration> get copyWith =>
      CopyWith$Query$TasksConfiguration(this, (i) => i);
}

abstract class CopyWith$Query$TasksConfiguration<TRes> {
  factory CopyWith$Query$TasksConfiguration(
    Query$TasksConfiguration instance,
    TRes Function(Query$TasksConfiguration) then,
  ) = _CopyWithImpl$Query$TasksConfiguration;

  factory CopyWith$Query$TasksConfiguration.stub(TRes res) =
      _CopyWithStubImpl$Query$TasksConfiguration;

  TRes call({
    Query$TasksConfiguration$configuration? configuration,
    String? $__typename,
  });
  CopyWith$Query$TasksConfiguration$configuration<TRes> get configuration;
}

class _CopyWithImpl$Query$TasksConfiguration<TRes>
    implements CopyWith$Query$TasksConfiguration<TRes> {
  _CopyWithImpl$Query$TasksConfiguration(this._instance, this._then);

  final Query$TasksConfiguration _instance;

  final TRes Function(Query$TasksConfiguration) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? configuration = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$TasksConfiguration(
      configuration: configuration == _undefined || configuration == null
          ? _instance.configuration
          : (configuration as Query$TasksConfiguration$configuration),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$TasksConfiguration$configuration<TRes> get configuration {
    final local$configuration = _instance.configuration;
    return CopyWith$Query$TasksConfiguration$configuration(
      local$configuration,
      (e) => call(configuration: e),
    );
  }
}

class _CopyWithStubImpl$Query$TasksConfiguration<TRes>
    implements CopyWith$Query$TasksConfiguration<TRes> {
  _CopyWithStubImpl$Query$TasksConfiguration(this._res);

  TRes _res;

  call({
    Query$TasksConfiguration$configuration? configuration,
    String? $__typename,
  }) => _res;

  CopyWith$Query$TasksConfiguration$configuration<TRes> get configuration =>
      CopyWith$Query$TasksConfiguration$configuration.stub(_res);
}

const documentNodeQueryTasksConfiguration = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'TasksConfiguration'),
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
                        name: NameNode(value: 'stashes'),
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
                              name: NameNode(value: 'excludeVideo'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(value: 'excludeImage'),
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
                        name: NameNode(value: 'previewSegments'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'previewSegmentDuration'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'previewExcludeStart'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'previewExcludeEnd'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'previewPreset'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'logLevel'),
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
                        name: NameNode(value: 'scan'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: SelectionSetNode(
                          selections: [
                            FieldNode(
                              name: NameNode(value: 'rescan'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(value: 'scanGenerateCovers'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(value: 'scanGeneratePreviews'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(
                                value: 'scanGenerateImagePreviews',
                              ),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(value: 'scanGenerateSprites'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(value: 'scanGeneratePhashes'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(value: 'scanGenerateImagePhashes'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(value: 'scanGenerateThumbnails'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(value: 'scanGenerateClipPreviews'),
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
                        name: NameNode(value: 'autoTag'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: SelectionSetNode(
                          selections: [
                            FieldNode(
                              name: NameNode(value: 'performers'),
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
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(value: 'tags'),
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
                        name: NameNode(value: 'generate'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: SelectionSetNode(
                          selections: [
                            FieldNode(
                              name: NameNode(value: 'covers'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(value: 'sprites'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(value: 'previews'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(value: 'imagePreviews'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(value: 'markers'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(value: 'markerImagePreviews'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(value: 'markerScreenshots'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(value: 'transcodes'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(value: 'phashes'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(
                                value: 'interactiveHeatmapsSpeeds',
                              ),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(value: 'imageThumbnails'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(value: 'clipPreviews'),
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
Query$TasksConfiguration _parserFn$Query$TasksConfiguration(
  Map<String, dynamic> data,
) => Query$TasksConfiguration.fromJson(data);
typedef OnQueryComplete$Query$TasksConfiguration = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$TasksConfiguration?,
);

class Options$Query$TasksConfiguration
    extends graphql.QueryOptions<Query$TasksConfiguration> {
  Options$Query$TasksConfiguration({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$TasksConfiguration? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$TasksConfiguration? onComplete,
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
                 data == null ? null : _parserFn$Query$TasksConfiguration(data),
               ),
         onError: onError,
         document: documentNodeQueryTasksConfiguration,
         parserFn: _parserFn$Query$TasksConfiguration,
       );

  final OnQueryComplete$Query$TasksConfiguration? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$TasksConfiguration
    extends graphql.WatchQueryOptions<Query$TasksConfiguration> {
  WatchOptions$Query$TasksConfiguration({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$TasksConfiguration? typedOptimisticResult,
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
         document: documentNodeQueryTasksConfiguration,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$TasksConfiguration,
       );
}

class FetchMoreOptions$Query$TasksConfiguration
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$TasksConfiguration({
    required graphql.UpdateQuery updateQuery,
  }) : super(
         updateQuery: updateQuery,
         document: documentNodeQueryTasksConfiguration,
       );
}

extension ClientExtension$Query$TasksConfiguration on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$TasksConfiguration>>
  query$TasksConfiguration([Options$Query$TasksConfiguration? options]) async =>
      await this.query(options ?? Options$Query$TasksConfiguration());

  graphql.ObservableQuery<Query$TasksConfiguration>
  watchQuery$TasksConfiguration([
    WatchOptions$Query$TasksConfiguration? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$TasksConfiguration());

  void writeQuery$TasksConfiguration({
    required Query$TasksConfiguration data,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(
        document: documentNodeQueryTasksConfiguration,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$TasksConfiguration? readQuery$TasksConfiguration({
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryTasksConfiguration,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$TasksConfiguration.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$TasksConfiguration>
useQuery$TasksConfiguration([Options$Query$TasksConfiguration? options]) =>
    graphql_flutter.useQuery(options ?? Options$Query$TasksConfiguration());
graphql.ObservableQuery<Query$TasksConfiguration>
useWatchQuery$TasksConfiguration([
  WatchOptions$Query$TasksConfiguration? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$TasksConfiguration(),
);

class Query$TasksConfiguration$Widget
    extends graphql_flutter.Query<Query$TasksConfiguration> {
  Query$TasksConfiguration$Widget({
    widgets.Key? key,
    Options$Query$TasksConfiguration? options,
    required graphql_flutter.QueryBuilder<Query$TasksConfiguration> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$TasksConfiguration(),
         builder: builder,
       );
}

class Query$TasksConfiguration$configuration {
  Query$TasksConfiguration$configuration({
    required this.general,
    required this.defaults,
    required this.ui,
    this.$__typename = 'ConfigResult',
  });

  factory Query$TasksConfiguration$configuration.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$general = json['general'];
    final l$defaults = json['defaults'];
    final l$ui = json['ui'];
    final l$$__typename = json['__typename'];
    return Query$TasksConfiguration$configuration(
      general: Query$TasksConfiguration$configuration$general.fromJson(
        (l$general as Map<String, dynamic>),
      ),
      defaults: Query$TasksConfiguration$configuration$defaults.fromJson(
        (l$defaults as Map<String, dynamic>),
      ),
      ui: mapFromJson(l$ui),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$TasksConfiguration$configuration$general general;

  final Query$TasksConfiguration$configuration$defaults defaults;

  final Map<String, dynamic> ui;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$general = general;
    _resultData['general'] = l$general.toJson();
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
    final l$defaults = defaults;
    final l$ui = ui;
    final l$$__typename = $__typename;
    return Object.hashAll([l$general, l$defaults, l$ui, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$TasksConfiguration$configuration ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$general = general;
    final lOther$general = other.general;
    if (l$general != lOther$general) {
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

extension UtilityExtension$Query$TasksConfiguration$configuration
    on Query$TasksConfiguration$configuration {
  CopyWith$Query$TasksConfiguration$configuration<
    Query$TasksConfiguration$configuration
  >
  get copyWith =>
      CopyWith$Query$TasksConfiguration$configuration(this, (i) => i);
}

abstract class CopyWith$Query$TasksConfiguration$configuration<TRes> {
  factory CopyWith$Query$TasksConfiguration$configuration(
    Query$TasksConfiguration$configuration instance,
    TRes Function(Query$TasksConfiguration$configuration) then,
  ) = _CopyWithImpl$Query$TasksConfiguration$configuration;

  factory CopyWith$Query$TasksConfiguration$configuration.stub(TRes res) =
      _CopyWithStubImpl$Query$TasksConfiguration$configuration;

  TRes call({
    Query$TasksConfiguration$configuration$general? general,
    Query$TasksConfiguration$configuration$defaults? defaults,
    Map<String, dynamic>? ui,
    String? $__typename,
  });
  CopyWith$Query$TasksConfiguration$configuration$general<TRes> get general;
  CopyWith$Query$TasksConfiguration$configuration$defaults<TRes> get defaults;
}

class _CopyWithImpl$Query$TasksConfiguration$configuration<TRes>
    implements CopyWith$Query$TasksConfiguration$configuration<TRes> {
  _CopyWithImpl$Query$TasksConfiguration$configuration(
    this._instance,
    this._then,
  );

  final Query$TasksConfiguration$configuration _instance;

  final TRes Function(Query$TasksConfiguration$configuration) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? general = _undefined,
    Object? defaults = _undefined,
    Object? ui = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$TasksConfiguration$configuration(
      general: general == _undefined || general == null
          ? _instance.general
          : (general as Query$TasksConfiguration$configuration$general),
      defaults: defaults == _undefined || defaults == null
          ? _instance.defaults
          : (defaults as Query$TasksConfiguration$configuration$defaults),
      ui: ui == _undefined || ui == null
          ? _instance.ui
          : (ui as Map<String, dynamic>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$TasksConfiguration$configuration$general<TRes> get general {
    final local$general = _instance.general;
    return CopyWith$Query$TasksConfiguration$configuration$general(
      local$general,
      (e) => call(general: e),
    );
  }

  CopyWith$Query$TasksConfiguration$configuration$defaults<TRes> get defaults {
    final local$defaults = _instance.defaults;
    return CopyWith$Query$TasksConfiguration$configuration$defaults(
      local$defaults,
      (e) => call(defaults: e),
    );
  }
}

class _CopyWithStubImpl$Query$TasksConfiguration$configuration<TRes>
    implements CopyWith$Query$TasksConfiguration$configuration<TRes> {
  _CopyWithStubImpl$Query$TasksConfiguration$configuration(this._res);

  TRes _res;

  call({
    Query$TasksConfiguration$configuration$general? general,
    Query$TasksConfiguration$configuration$defaults? defaults,
    Map<String, dynamic>? ui,
    String? $__typename,
  }) => _res;

  CopyWith$Query$TasksConfiguration$configuration$general<TRes> get general =>
      CopyWith$Query$TasksConfiguration$configuration$general.stub(_res);

  CopyWith$Query$TasksConfiguration$configuration$defaults<TRes> get defaults =>
      CopyWith$Query$TasksConfiguration$configuration$defaults.stub(_res);
}

class Query$TasksConfiguration$configuration$general {
  Query$TasksConfiguration$configuration$general({
    required this.stashes,
    required this.previewSegments,
    required this.previewSegmentDuration,
    required this.previewExcludeStart,
    required this.previewExcludeEnd,
    required this.previewPreset,
    required this.logLevel,
    this.$__typename = 'ConfigGeneralResult',
  });

  factory Query$TasksConfiguration$configuration$general.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$stashes = json['stashes'];
    final l$previewSegments = json['previewSegments'];
    final l$previewSegmentDuration = json['previewSegmentDuration'];
    final l$previewExcludeStart = json['previewExcludeStart'];
    final l$previewExcludeEnd = json['previewExcludeEnd'];
    final l$previewPreset = json['previewPreset'];
    final l$logLevel = json['logLevel'];
    final l$$__typename = json['__typename'];
    return Query$TasksConfiguration$configuration$general(
      stashes: (l$stashes as List<dynamic>)
          .map(
            (e) =>
                Query$TasksConfiguration$configuration$general$stashes.fromJson(
                  (e as Map<String, dynamic>),
                ),
          )
          .toList(),
      previewSegments: (l$previewSegments as int),
      previewSegmentDuration: (l$previewSegmentDuration as num).toDouble(),
      previewExcludeStart: (l$previewExcludeStart as String),
      previewExcludeEnd: (l$previewExcludeEnd as String),
      previewPreset: fromJson$Enum$PreviewPreset((l$previewPreset as String)),
      logLevel: (l$logLevel as String),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Query$TasksConfiguration$configuration$general$stashes> stashes;

  final int previewSegments;

  final double previewSegmentDuration;

  final String previewExcludeStart;

  final String previewExcludeEnd;

  final Enum$PreviewPreset previewPreset;

  final String logLevel;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$stashes = stashes;
    _resultData['stashes'] = l$stashes.map((e) => e.toJson()).toList();
    final l$previewSegments = previewSegments;
    _resultData['previewSegments'] = l$previewSegments;
    final l$previewSegmentDuration = previewSegmentDuration;
    _resultData['previewSegmentDuration'] = l$previewSegmentDuration;
    final l$previewExcludeStart = previewExcludeStart;
    _resultData['previewExcludeStart'] = l$previewExcludeStart;
    final l$previewExcludeEnd = previewExcludeEnd;
    _resultData['previewExcludeEnd'] = l$previewExcludeEnd;
    final l$previewPreset = previewPreset;
    _resultData['previewPreset'] = toJson$Enum$PreviewPreset(l$previewPreset);
    final l$logLevel = logLevel;
    _resultData['logLevel'] = l$logLevel;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$stashes = stashes;
    final l$previewSegments = previewSegments;
    final l$previewSegmentDuration = previewSegmentDuration;
    final l$previewExcludeStart = previewExcludeStart;
    final l$previewExcludeEnd = previewExcludeEnd;
    final l$previewPreset = previewPreset;
    final l$logLevel = logLevel;
    final l$$__typename = $__typename;
    return Object.hashAll([
      Object.hashAll(l$stashes.map((v) => v)),
      l$previewSegments,
      l$previewSegmentDuration,
      l$previewExcludeStart,
      l$previewExcludeEnd,
      l$previewPreset,
      l$logLevel,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$TasksConfiguration$configuration$general ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$stashes = stashes;
    final lOther$stashes = other.stashes;
    if (l$stashes.length != lOther$stashes.length) {
      return false;
    }
    for (int i = 0; i < l$stashes.length; i++) {
      final l$stashes$entry = l$stashes[i];
      final lOther$stashes$entry = lOther$stashes[i];
      if (l$stashes$entry != lOther$stashes$entry) {
        return false;
      }
    }
    final l$previewSegments = previewSegments;
    final lOther$previewSegments = other.previewSegments;
    if (l$previewSegments != lOther$previewSegments) {
      return false;
    }
    final l$previewSegmentDuration = previewSegmentDuration;
    final lOther$previewSegmentDuration = other.previewSegmentDuration;
    if (l$previewSegmentDuration != lOther$previewSegmentDuration) {
      return false;
    }
    final l$previewExcludeStart = previewExcludeStart;
    final lOther$previewExcludeStart = other.previewExcludeStart;
    if (l$previewExcludeStart != lOther$previewExcludeStart) {
      return false;
    }
    final l$previewExcludeEnd = previewExcludeEnd;
    final lOther$previewExcludeEnd = other.previewExcludeEnd;
    if (l$previewExcludeEnd != lOther$previewExcludeEnd) {
      return false;
    }
    final l$previewPreset = previewPreset;
    final lOther$previewPreset = other.previewPreset;
    if (l$previewPreset != lOther$previewPreset) {
      return false;
    }
    final l$logLevel = logLevel;
    final lOther$logLevel = other.logLevel;
    if (l$logLevel != lOther$logLevel) {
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

extension UtilityExtension$Query$TasksConfiguration$configuration$general
    on Query$TasksConfiguration$configuration$general {
  CopyWith$Query$TasksConfiguration$configuration$general<
    Query$TasksConfiguration$configuration$general
  >
  get copyWith =>
      CopyWith$Query$TasksConfiguration$configuration$general(this, (i) => i);
}

abstract class CopyWith$Query$TasksConfiguration$configuration$general<TRes> {
  factory CopyWith$Query$TasksConfiguration$configuration$general(
    Query$TasksConfiguration$configuration$general instance,
    TRes Function(Query$TasksConfiguration$configuration$general) then,
  ) = _CopyWithImpl$Query$TasksConfiguration$configuration$general;

  factory CopyWith$Query$TasksConfiguration$configuration$general.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$TasksConfiguration$configuration$general;

  TRes call({
    List<Query$TasksConfiguration$configuration$general$stashes>? stashes,
    int? previewSegments,
    double? previewSegmentDuration,
    String? previewExcludeStart,
    String? previewExcludeEnd,
    Enum$PreviewPreset? previewPreset,
    String? logLevel,
    String? $__typename,
  });
  TRes stashes(
    Iterable<Query$TasksConfiguration$configuration$general$stashes> Function(
      Iterable<
        CopyWith$Query$TasksConfiguration$configuration$general$stashes<
          Query$TasksConfiguration$configuration$general$stashes
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$TasksConfiguration$configuration$general<TRes>
    implements CopyWith$Query$TasksConfiguration$configuration$general<TRes> {
  _CopyWithImpl$Query$TasksConfiguration$configuration$general(
    this._instance,
    this._then,
  );

  final Query$TasksConfiguration$configuration$general _instance;

  final TRes Function(Query$TasksConfiguration$configuration$general) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? stashes = _undefined,
    Object? previewSegments = _undefined,
    Object? previewSegmentDuration = _undefined,
    Object? previewExcludeStart = _undefined,
    Object? previewExcludeEnd = _undefined,
    Object? previewPreset = _undefined,
    Object? logLevel = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$TasksConfiguration$configuration$general(
      stashes: stashes == _undefined || stashes == null
          ? _instance.stashes
          : (stashes
                as List<
                  Query$TasksConfiguration$configuration$general$stashes
                >),
      previewSegments: previewSegments == _undefined || previewSegments == null
          ? _instance.previewSegments
          : (previewSegments as int),
      previewSegmentDuration:
          previewSegmentDuration == _undefined || previewSegmentDuration == null
          ? _instance.previewSegmentDuration
          : (previewSegmentDuration as double),
      previewExcludeStart:
          previewExcludeStart == _undefined || previewExcludeStart == null
          ? _instance.previewExcludeStart
          : (previewExcludeStart as String),
      previewExcludeEnd:
          previewExcludeEnd == _undefined || previewExcludeEnd == null
          ? _instance.previewExcludeEnd
          : (previewExcludeEnd as String),
      previewPreset: previewPreset == _undefined || previewPreset == null
          ? _instance.previewPreset
          : (previewPreset as Enum$PreviewPreset),
      logLevel: logLevel == _undefined || logLevel == null
          ? _instance.logLevel
          : (logLevel as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes stashes(
    Iterable<Query$TasksConfiguration$configuration$general$stashes> Function(
      Iterable<
        CopyWith$Query$TasksConfiguration$configuration$general$stashes<
          Query$TasksConfiguration$configuration$general$stashes
        >
      >,
    )
    _fn,
  ) => call(
    stashes: _fn(
      _instance.stashes.map(
        (e) => CopyWith$Query$TasksConfiguration$configuration$general$stashes(
          e,
          (i) => i,
        ),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$TasksConfiguration$configuration$general<TRes>
    implements CopyWith$Query$TasksConfiguration$configuration$general<TRes> {
  _CopyWithStubImpl$Query$TasksConfiguration$configuration$general(this._res);

  TRes _res;

  call({
    List<Query$TasksConfiguration$configuration$general$stashes>? stashes,
    int? previewSegments,
    double? previewSegmentDuration,
    String? previewExcludeStart,
    String? previewExcludeEnd,
    Enum$PreviewPreset? previewPreset,
    String? logLevel,
    String? $__typename,
  }) => _res;

  stashes(_fn) => _res;
}

class Query$TasksConfiguration$configuration$general$stashes {
  Query$TasksConfiguration$configuration$general$stashes({
    required this.path,
    required this.excludeVideo,
    required this.excludeImage,
    this.$__typename = 'StashConfig',
  });

  factory Query$TasksConfiguration$configuration$general$stashes.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$path = json['path'];
    final l$excludeVideo = json['excludeVideo'];
    final l$excludeImage = json['excludeImage'];
    final l$$__typename = json['__typename'];
    return Query$TasksConfiguration$configuration$general$stashes(
      path: (l$path as String),
      excludeVideo: (l$excludeVideo as bool),
      excludeImage: (l$excludeImage as bool),
      $__typename: (l$$__typename as String),
    );
  }

  final String path;

  final bool excludeVideo;

  final bool excludeImage;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$path = path;
    _resultData['path'] = l$path;
    final l$excludeVideo = excludeVideo;
    _resultData['excludeVideo'] = l$excludeVideo;
    final l$excludeImage = excludeImage;
    _resultData['excludeImage'] = l$excludeImage;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$path = path;
    final l$excludeVideo = excludeVideo;
    final l$excludeImage = excludeImage;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$path,
      l$excludeVideo,
      l$excludeImage,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$TasksConfiguration$configuration$general$stashes ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$path = path;
    final lOther$path = other.path;
    if (l$path != lOther$path) {
      return false;
    }
    final l$excludeVideo = excludeVideo;
    final lOther$excludeVideo = other.excludeVideo;
    if (l$excludeVideo != lOther$excludeVideo) {
      return false;
    }
    final l$excludeImage = excludeImage;
    final lOther$excludeImage = other.excludeImage;
    if (l$excludeImage != lOther$excludeImage) {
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

extension UtilityExtension$Query$TasksConfiguration$configuration$general$stashes
    on Query$TasksConfiguration$configuration$general$stashes {
  CopyWith$Query$TasksConfiguration$configuration$general$stashes<
    Query$TasksConfiguration$configuration$general$stashes
  >
  get copyWith =>
      CopyWith$Query$TasksConfiguration$configuration$general$stashes(
        this,
        (i) => i,
      );
}

abstract class CopyWith$Query$TasksConfiguration$configuration$general$stashes<
  TRes
> {
  factory CopyWith$Query$TasksConfiguration$configuration$general$stashes(
    Query$TasksConfiguration$configuration$general$stashes instance,
    TRes Function(Query$TasksConfiguration$configuration$general$stashes) then,
  ) = _CopyWithImpl$Query$TasksConfiguration$configuration$general$stashes;

  factory CopyWith$Query$TasksConfiguration$configuration$general$stashes.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$TasksConfiguration$configuration$general$stashes;

  TRes call({
    String? path,
    bool? excludeVideo,
    bool? excludeImage,
    String? $__typename,
  });
}

class _CopyWithImpl$Query$TasksConfiguration$configuration$general$stashes<TRes>
    implements
        CopyWith$Query$TasksConfiguration$configuration$general$stashes<TRes> {
  _CopyWithImpl$Query$TasksConfiguration$configuration$general$stashes(
    this._instance,
    this._then,
  );

  final Query$TasksConfiguration$configuration$general$stashes _instance;

  final TRes Function(Query$TasksConfiguration$configuration$general$stashes)
  _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? path = _undefined,
    Object? excludeVideo = _undefined,
    Object? excludeImage = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$TasksConfiguration$configuration$general$stashes(
      path: path == _undefined || path == null
          ? _instance.path
          : (path as String),
      excludeVideo: excludeVideo == _undefined || excludeVideo == null
          ? _instance.excludeVideo
          : (excludeVideo as bool),
      excludeImage: excludeImage == _undefined || excludeImage == null
          ? _instance.excludeImage
          : (excludeImage as bool),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$TasksConfiguration$configuration$general$stashes<
  TRes
>
    implements
        CopyWith$Query$TasksConfiguration$configuration$general$stashes<TRes> {
  _CopyWithStubImpl$Query$TasksConfiguration$configuration$general$stashes(
    this._res,
  );

  TRes _res;

  call({
    String? path,
    bool? excludeVideo,
    bool? excludeImage,
    String? $__typename,
  }) => _res;
}

class Query$TasksConfiguration$configuration$defaults {
  Query$TasksConfiguration$configuration$defaults({
    this.scan,
    this.autoTag,
    this.generate,
    this.$__typename = 'ConfigDefaultSettingsResult',
  });

  factory Query$TasksConfiguration$configuration$defaults.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$scan = json['scan'];
    final l$autoTag = json['autoTag'];
    final l$generate = json['generate'];
    final l$$__typename = json['__typename'];
    return Query$TasksConfiguration$configuration$defaults(
      scan: l$scan == null
          ? null
          : Query$TasksConfiguration$configuration$defaults$scan.fromJson(
              (l$scan as Map<String, dynamic>),
            ),
      autoTag: l$autoTag == null
          ? null
          : Query$TasksConfiguration$configuration$defaults$autoTag.fromJson(
              (l$autoTag as Map<String, dynamic>),
            ),
      generate: l$generate == null
          ? null
          : Query$TasksConfiguration$configuration$defaults$generate.fromJson(
              (l$generate as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$TasksConfiguration$configuration$defaults$scan? scan;

  final Query$TasksConfiguration$configuration$defaults$autoTag? autoTag;

  final Query$TasksConfiguration$configuration$defaults$generate? generate;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$scan = scan;
    _resultData['scan'] = l$scan?.toJson();
    final l$autoTag = autoTag;
    _resultData['autoTag'] = l$autoTag?.toJson();
    final l$generate = generate;
    _resultData['generate'] = l$generate?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$scan = scan;
    final l$autoTag = autoTag;
    final l$generate = generate;
    final l$$__typename = $__typename;
    return Object.hashAll([l$scan, l$autoTag, l$generate, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$TasksConfiguration$configuration$defaults ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$scan = scan;
    final lOther$scan = other.scan;
    if (l$scan != lOther$scan) {
      return false;
    }
    final l$autoTag = autoTag;
    final lOther$autoTag = other.autoTag;
    if (l$autoTag != lOther$autoTag) {
      return false;
    }
    final l$generate = generate;
    final lOther$generate = other.generate;
    if (l$generate != lOther$generate) {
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

extension UtilityExtension$Query$TasksConfiguration$configuration$defaults
    on Query$TasksConfiguration$configuration$defaults {
  CopyWith$Query$TasksConfiguration$configuration$defaults<
    Query$TasksConfiguration$configuration$defaults
  >
  get copyWith =>
      CopyWith$Query$TasksConfiguration$configuration$defaults(this, (i) => i);
}

abstract class CopyWith$Query$TasksConfiguration$configuration$defaults<TRes> {
  factory CopyWith$Query$TasksConfiguration$configuration$defaults(
    Query$TasksConfiguration$configuration$defaults instance,
    TRes Function(Query$TasksConfiguration$configuration$defaults) then,
  ) = _CopyWithImpl$Query$TasksConfiguration$configuration$defaults;

  factory CopyWith$Query$TasksConfiguration$configuration$defaults.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$TasksConfiguration$configuration$defaults;

  TRes call({
    Query$TasksConfiguration$configuration$defaults$scan? scan,
    Query$TasksConfiguration$configuration$defaults$autoTag? autoTag,
    Query$TasksConfiguration$configuration$defaults$generate? generate,
    String? $__typename,
  });
  CopyWith$Query$TasksConfiguration$configuration$defaults$scan<TRes> get scan;
  CopyWith$Query$TasksConfiguration$configuration$defaults$autoTag<TRes>
  get autoTag;
  CopyWith$Query$TasksConfiguration$configuration$defaults$generate<TRes>
  get generate;
}

class _CopyWithImpl$Query$TasksConfiguration$configuration$defaults<TRes>
    implements CopyWith$Query$TasksConfiguration$configuration$defaults<TRes> {
  _CopyWithImpl$Query$TasksConfiguration$configuration$defaults(
    this._instance,
    this._then,
  );

  final Query$TasksConfiguration$configuration$defaults _instance;

  final TRes Function(Query$TasksConfiguration$configuration$defaults) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? scan = _undefined,
    Object? autoTag = _undefined,
    Object? generate = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$TasksConfiguration$configuration$defaults(
      scan: scan == _undefined
          ? _instance.scan
          : (scan as Query$TasksConfiguration$configuration$defaults$scan?),
      autoTag: autoTag == _undefined
          ? _instance.autoTag
          : (autoTag
                as Query$TasksConfiguration$configuration$defaults$autoTag?),
      generate: generate == _undefined
          ? _instance.generate
          : (generate
                as Query$TasksConfiguration$configuration$defaults$generate?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$TasksConfiguration$configuration$defaults$scan<TRes> get scan {
    final local$scan = _instance.scan;
    return local$scan == null
        ? CopyWith$Query$TasksConfiguration$configuration$defaults$scan.stub(
            _then(_instance),
          )
        : CopyWith$Query$TasksConfiguration$configuration$defaults$scan(
            local$scan,
            (e) => call(scan: e),
          );
  }

  CopyWith$Query$TasksConfiguration$configuration$defaults$autoTag<TRes>
  get autoTag {
    final local$autoTag = _instance.autoTag;
    return local$autoTag == null
        ? CopyWith$Query$TasksConfiguration$configuration$defaults$autoTag.stub(
            _then(_instance),
          )
        : CopyWith$Query$TasksConfiguration$configuration$defaults$autoTag(
            local$autoTag,
            (e) => call(autoTag: e),
          );
  }

  CopyWith$Query$TasksConfiguration$configuration$defaults$generate<TRes>
  get generate {
    final local$generate = _instance.generate;
    return local$generate == null
        ? CopyWith$Query$TasksConfiguration$configuration$defaults$generate.stub(
            _then(_instance),
          )
        : CopyWith$Query$TasksConfiguration$configuration$defaults$generate(
            local$generate,
            (e) => call(generate: e),
          );
  }
}

class _CopyWithStubImpl$Query$TasksConfiguration$configuration$defaults<TRes>
    implements CopyWith$Query$TasksConfiguration$configuration$defaults<TRes> {
  _CopyWithStubImpl$Query$TasksConfiguration$configuration$defaults(this._res);

  TRes _res;

  call({
    Query$TasksConfiguration$configuration$defaults$scan? scan,
    Query$TasksConfiguration$configuration$defaults$autoTag? autoTag,
    Query$TasksConfiguration$configuration$defaults$generate? generate,
    String? $__typename,
  }) => _res;

  CopyWith$Query$TasksConfiguration$configuration$defaults$scan<TRes>
  get scan =>
      CopyWith$Query$TasksConfiguration$configuration$defaults$scan.stub(_res);

  CopyWith$Query$TasksConfiguration$configuration$defaults$autoTag<TRes>
  get autoTag =>
      CopyWith$Query$TasksConfiguration$configuration$defaults$autoTag.stub(
        _res,
      );

  CopyWith$Query$TasksConfiguration$configuration$defaults$generate<TRes>
  get generate =>
      CopyWith$Query$TasksConfiguration$configuration$defaults$generate.stub(
        _res,
      );
}

class Query$TasksConfiguration$configuration$defaults$scan {
  Query$TasksConfiguration$configuration$defaults$scan({
    required this.rescan,
    required this.scanGenerateCovers,
    required this.scanGeneratePreviews,
    required this.scanGenerateImagePreviews,
    required this.scanGenerateSprites,
    required this.scanGeneratePhashes,
    this.scanGenerateImagePhashes,
    required this.scanGenerateThumbnails,
    required this.scanGenerateClipPreviews,
    this.$__typename = 'ScanMetadataOptions',
  });

  factory Query$TasksConfiguration$configuration$defaults$scan.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$rescan = json['rescan'];
    final l$scanGenerateCovers = json['scanGenerateCovers'];
    final l$scanGeneratePreviews = json['scanGeneratePreviews'];
    final l$scanGenerateImagePreviews = json['scanGenerateImagePreviews'];
    final l$scanGenerateSprites = json['scanGenerateSprites'];
    final l$scanGeneratePhashes = json['scanGeneratePhashes'];
    final l$scanGenerateImagePhashes = json['scanGenerateImagePhashes'];
    final l$scanGenerateThumbnails = json['scanGenerateThumbnails'];
    final l$scanGenerateClipPreviews = json['scanGenerateClipPreviews'];
    final l$$__typename = json['__typename'];
    return Query$TasksConfiguration$configuration$defaults$scan(
      rescan: (l$rescan as bool),
      scanGenerateCovers: (l$scanGenerateCovers as bool),
      scanGeneratePreviews: (l$scanGeneratePreviews as bool),
      scanGenerateImagePreviews: (l$scanGenerateImagePreviews as bool),
      scanGenerateSprites: (l$scanGenerateSprites as bool),
      scanGeneratePhashes: (l$scanGeneratePhashes as bool),
      scanGenerateImagePhashes: (l$scanGenerateImagePhashes as bool?),
      scanGenerateThumbnails: (l$scanGenerateThumbnails as bool),
      scanGenerateClipPreviews: (l$scanGenerateClipPreviews as bool),
      $__typename: (l$$__typename as String),
    );
  }

  final bool rescan;

  final bool scanGenerateCovers;

  final bool scanGeneratePreviews;

  final bool scanGenerateImagePreviews;

  final bool scanGenerateSprites;

  final bool scanGeneratePhashes;

  final bool? scanGenerateImagePhashes;

  final bool scanGenerateThumbnails;

  final bool scanGenerateClipPreviews;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$rescan = rescan;
    _resultData['rescan'] = l$rescan;
    final l$scanGenerateCovers = scanGenerateCovers;
    _resultData['scanGenerateCovers'] = l$scanGenerateCovers;
    final l$scanGeneratePreviews = scanGeneratePreviews;
    _resultData['scanGeneratePreviews'] = l$scanGeneratePreviews;
    final l$scanGenerateImagePreviews = scanGenerateImagePreviews;
    _resultData['scanGenerateImagePreviews'] = l$scanGenerateImagePreviews;
    final l$scanGenerateSprites = scanGenerateSprites;
    _resultData['scanGenerateSprites'] = l$scanGenerateSprites;
    final l$scanGeneratePhashes = scanGeneratePhashes;
    _resultData['scanGeneratePhashes'] = l$scanGeneratePhashes;
    final l$scanGenerateImagePhashes = scanGenerateImagePhashes;
    _resultData['scanGenerateImagePhashes'] = l$scanGenerateImagePhashes;
    final l$scanGenerateThumbnails = scanGenerateThumbnails;
    _resultData['scanGenerateThumbnails'] = l$scanGenerateThumbnails;
    final l$scanGenerateClipPreviews = scanGenerateClipPreviews;
    _resultData['scanGenerateClipPreviews'] = l$scanGenerateClipPreviews;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$rescan = rescan;
    final l$scanGenerateCovers = scanGenerateCovers;
    final l$scanGeneratePreviews = scanGeneratePreviews;
    final l$scanGenerateImagePreviews = scanGenerateImagePreviews;
    final l$scanGenerateSprites = scanGenerateSprites;
    final l$scanGeneratePhashes = scanGeneratePhashes;
    final l$scanGenerateImagePhashes = scanGenerateImagePhashes;
    final l$scanGenerateThumbnails = scanGenerateThumbnails;
    final l$scanGenerateClipPreviews = scanGenerateClipPreviews;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$rescan,
      l$scanGenerateCovers,
      l$scanGeneratePreviews,
      l$scanGenerateImagePreviews,
      l$scanGenerateSprites,
      l$scanGeneratePhashes,
      l$scanGenerateImagePhashes,
      l$scanGenerateThumbnails,
      l$scanGenerateClipPreviews,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$TasksConfiguration$configuration$defaults$scan ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$rescan = rescan;
    final lOther$rescan = other.rescan;
    if (l$rescan != lOther$rescan) {
      return false;
    }
    final l$scanGenerateCovers = scanGenerateCovers;
    final lOther$scanGenerateCovers = other.scanGenerateCovers;
    if (l$scanGenerateCovers != lOther$scanGenerateCovers) {
      return false;
    }
    final l$scanGeneratePreviews = scanGeneratePreviews;
    final lOther$scanGeneratePreviews = other.scanGeneratePreviews;
    if (l$scanGeneratePreviews != lOther$scanGeneratePreviews) {
      return false;
    }
    final l$scanGenerateImagePreviews = scanGenerateImagePreviews;
    final lOther$scanGenerateImagePreviews = other.scanGenerateImagePreviews;
    if (l$scanGenerateImagePreviews != lOther$scanGenerateImagePreviews) {
      return false;
    }
    final l$scanGenerateSprites = scanGenerateSprites;
    final lOther$scanGenerateSprites = other.scanGenerateSprites;
    if (l$scanGenerateSprites != lOther$scanGenerateSprites) {
      return false;
    }
    final l$scanGeneratePhashes = scanGeneratePhashes;
    final lOther$scanGeneratePhashes = other.scanGeneratePhashes;
    if (l$scanGeneratePhashes != lOther$scanGeneratePhashes) {
      return false;
    }
    final l$scanGenerateImagePhashes = scanGenerateImagePhashes;
    final lOther$scanGenerateImagePhashes = other.scanGenerateImagePhashes;
    if (l$scanGenerateImagePhashes != lOther$scanGenerateImagePhashes) {
      return false;
    }
    final l$scanGenerateThumbnails = scanGenerateThumbnails;
    final lOther$scanGenerateThumbnails = other.scanGenerateThumbnails;
    if (l$scanGenerateThumbnails != lOther$scanGenerateThumbnails) {
      return false;
    }
    final l$scanGenerateClipPreviews = scanGenerateClipPreviews;
    final lOther$scanGenerateClipPreviews = other.scanGenerateClipPreviews;
    if (l$scanGenerateClipPreviews != lOther$scanGenerateClipPreviews) {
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

extension UtilityExtension$Query$TasksConfiguration$configuration$defaults$scan
    on Query$TasksConfiguration$configuration$defaults$scan {
  CopyWith$Query$TasksConfiguration$configuration$defaults$scan<
    Query$TasksConfiguration$configuration$defaults$scan
  >
  get copyWith => CopyWith$Query$TasksConfiguration$configuration$defaults$scan(
    this,
    (i) => i,
  );
}

abstract class CopyWith$Query$TasksConfiguration$configuration$defaults$scan<
  TRes
> {
  factory CopyWith$Query$TasksConfiguration$configuration$defaults$scan(
    Query$TasksConfiguration$configuration$defaults$scan instance,
    TRes Function(Query$TasksConfiguration$configuration$defaults$scan) then,
  ) = _CopyWithImpl$Query$TasksConfiguration$configuration$defaults$scan;

  factory CopyWith$Query$TasksConfiguration$configuration$defaults$scan.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$TasksConfiguration$configuration$defaults$scan;

  TRes call({
    bool? rescan,
    bool? scanGenerateCovers,
    bool? scanGeneratePreviews,
    bool? scanGenerateImagePreviews,
    bool? scanGenerateSprites,
    bool? scanGeneratePhashes,
    bool? scanGenerateImagePhashes,
    bool? scanGenerateThumbnails,
    bool? scanGenerateClipPreviews,
    String? $__typename,
  });
}

class _CopyWithImpl$Query$TasksConfiguration$configuration$defaults$scan<TRes>
    implements
        CopyWith$Query$TasksConfiguration$configuration$defaults$scan<TRes> {
  _CopyWithImpl$Query$TasksConfiguration$configuration$defaults$scan(
    this._instance,
    this._then,
  );

  final Query$TasksConfiguration$configuration$defaults$scan _instance;

  final TRes Function(Query$TasksConfiguration$configuration$defaults$scan)
  _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? rescan = _undefined,
    Object? scanGenerateCovers = _undefined,
    Object? scanGeneratePreviews = _undefined,
    Object? scanGenerateImagePreviews = _undefined,
    Object? scanGenerateSprites = _undefined,
    Object? scanGeneratePhashes = _undefined,
    Object? scanGenerateImagePhashes = _undefined,
    Object? scanGenerateThumbnails = _undefined,
    Object? scanGenerateClipPreviews = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$TasksConfiguration$configuration$defaults$scan(
      rescan: rescan == _undefined || rescan == null
          ? _instance.rescan
          : (rescan as bool),
      scanGenerateCovers:
          scanGenerateCovers == _undefined || scanGenerateCovers == null
          ? _instance.scanGenerateCovers
          : (scanGenerateCovers as bool),
      scanGeneratePreviews:
          scanGeneratePreviews == _undefined || scanGeneratePreviews == null
          ? _instance.scanGeneratePreviews
          : (scanGeneratePreviews as bool),
      scanGenerateImagePreviews:
          scanGenerateImagePreviews == _undefined ||
              scanGenerateImagePreviews == null
          ? _instance.scanGenerateImagePreviews
          : (scanGenerateImagePreviews as bool),
      scanGenerateSprites:
          scanGenerateSprites == _undefined || scanGenerateSprites == null
          ? _instance.scanGenerateSprites
          : (scanGenerateSprites as bool),
      scanGeneratePhashes:
          scanGeneratePhashes == _undefined || scanGeneratePhashes == null
          ? _instance.scanGeneratePhashes
          : (scanGeneratePhashes as bool),
      scanGenerateImagePhashes: scanGenerateImagePhashes == _undefined
          ? _instance.scanGenerateImagePhashes
          : (scanGenerateImagePhashes as bool?),
      scanGenerateThumbnails:
          scanGenerateThumbnails == _undefined || scanGenerateThumbnails == null
          ? _instance.scanGenerateThumbnails
          : (scanGenerateThumbnails as bool),
      scanGenerateClipPreviews:
          scanGenerateClipPreviews == _undefined ||
              scanGenerateClipPreviews == null
          ? _instance.scanGenerateClipPreviews
          : (scanGenerateClipPreviews as bool),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$TasksConfiguration$configuration$defaults$scan<
  TRes
>
    implements
        CopyWith$Query$TasksConfiguration$configuration$defaults$scan<TRes> {
  _CopyWithStubImpl$Query$TasksConfiguration$configuration$defaults$scan(
    this._res,
  );

  TRes _res;

  call({
    bool? rescan,
    bool? scanGenerateCovers,
    bool? scanGeneratePreviews,
    bool? scanGenerateImagePreviews,
    bool? scanGenerateSprites,
    bool? scanGeneratePhashes,
    bool? scanGenerateImagePhashes,
    bool? scanGenerateThumbnails,
    bool? scanGenerateClipPreviews,
    String? $__typename,
  }) => _res;
}

class Query$TasksConfiguration$configuration$defaults$autoTag {
  Query$TasksConfiguration$configuration$defaults$autoTag({
    this.performers,
    this.studios,
    this.tags,
    this.$__typename = 'AutoTagMetadataOptions',
  });

  factory Query$TasksConfiguration$configuration$defaults$autoTag.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$performers = json['performers'];
    final l$studios = json['studios'];
    final l$tags = json['tags'];
    final l$$__typename = json['__typename'];
    return Query$TasksConfiguration$configuration$defaults$autoTag(
      performers: (l$performers as List<dynamic>?)
          ?.map((e) => (e as String))
          .toList(),
      studios: (l$studios as List<dynamic>?)
          ?.map((e) => (e as String))
          .toList(),
      tags: (l$tags as List<dynamic>?)?.map((e) => (e as String)).toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<String>? performers;

  final List<String>? studios;

  final List<String>? tags;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$performers = performers;
    _resultData['performers'] = l$performers?.map((e) => e).toList();
    final l$studios = studios;
    _resultData['studios'] = l$studios?.map((e) => e).toList();
    final l$tags = tags;
    _resultData['tags'] = l$tags?.map((e) => e).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$performers = performers;
    final l$studios = studios;
    final l$tags = tags;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$performers == null ? null : Object.hashAll(l$performers.map((v) => v)),
      l$studios == null ? null : Object.hashAll(l$studios.map((v) => v)),
      l$tags == null ? null : Object.hashAll(l$tags.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$TasksConfiguration$configuration$defaults$autoTag ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$performers = performers;
    final lOther$performers = other.performers;
    if (l$performers != null && lOther$performers != null) {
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
    } else if (l$performers != lOther$performers) {
      return false;
    }
    final l$studios = studios;
    final lOther$studios = other.studios;
    if (l$studios != null && lOther$studios != null) {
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
    } else if (l$studios != lOther$studios) {
      return false;
    }
    final l$tags = tags;
    final lOther$tags = other.tags;
    if (l$tags != null && lOther$tags != null) {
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
    } else if (l$tags != lOther$tags) {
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

extension UtilityExtension$Query$TasksConfiguration$configuration$defaults$autoTag
    on Query$TasksConfiguration$configuration$defaults$autoTag {
  CopyWith$Query$TasksConfiguration$configuration$defaults$autoTag<
    Query$TasksConfiguration$configuration$defaults$autoTag
  >
  get copyWith =>
      CopyWith$Query$TasksConfiguration$configuration$defaults$autoTag(
        this,
        (i) => i,
      );
}

abstract class CopyWith$Query$TasksConfiguration$configuration$defaults$autoTag<
  TRes
> {
  factory CopyWith$Query$TasksConfiguration$configuration$defaults$autoTag(
    Query$TasksConfiguration$configuration$defaults$autoTag instance,
    TRes Function(Query$TasksConfiguration$configuration$defaults$autoTag) then,
  ) = _CopyWithImpl$Query$TasksConfiguration$configuration$defaults$autoTag;

  factory CopyWith$Query$TasksConfiguration$configuration$defaults$autoTag.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$TasksConfiguration$configuration$defaults$autoTag;

  TRes call({
    List<String>? performers,
    List<String>? studios,
    List<String>? tags,
    String? $__typename,
  });
}

class _CopyWithImpl$Query$TasksConfiguration$configuration$defaults$autoTag<
  TRes
>
    implements
        CopyWith$Query$TasksConfiguration$configuration$defaults$autoTag<TRes> {
  _CopyWithImpl$Query$TasksConfiguration$configuration$defaults$autoTag(
    this._instance,
    this._then,
  );

  final Query$TasksConfiguration$configuration$defaults$autoTag _instance;

  final TRes Function(Query$TasksConfiguration$configuration$defaults$autoTag)
  _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? performers = _undefined,
    Object? studios = _undefined,
    Object? tags = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$TasksConfiguration$configuration$defaults$autoTag(
      performers: performers == _undefined
          ? _instance.performers
          : (performers as List<String>?),
      studios: studios == _undefined
          ? _instance.studios
          : (studios as List<String>?),
      tags: tags == _undefined ? _instance.tags : (tags as List<String>?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$TasksConfiguration$configuration$defaults$autoTag<
  TRes
>
    implements
        CopyWith$Query$TasksConfiguration$configuration$defaults$autoTag<TRes> {
  _CopyWithStubImpl$Query$TasksConfiguration$configuration$defaults$autoTag(
    this._res,
  );

  TRes _res;

  call({
    List<String>? performers,
    List<String>? studios,
    List<String>? tags,
    String? $__typename,
  }) => _res;
}

class Query$TasksConfiguration$configuration$defaults$generate {
  Query$TasksConfiguration$configuration$defaults$generate({
    this.covers,
    this.sprites,
    this.previews,
    this.imagePreviews,
    this.markers,
    this.markerImagePreviews,
    this.markerScreenshots,
    this.transcodes,
    this.phashes,
    this.interactiveHeatmapsSpeeds,
    this.imageThumbnails,
    this.clipPreviews,
    this.$__typename = 'GenerateMetadataOptions',
  });

  factory Query$TasksConfiguration$configuration$defaults$generate.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$covers = json['covers'];
    final l$sprites = json['sprites'];
    final l$previews = json['previews'];
    final l$imagePreviews = json['imagePreviews'];
    final l$markers = json['markers'];
    final l$markerImagePreviews = json['markerImagePreviews'];
    final l$markerScreenshots = json['markerScreenshots'];
    final l$transcodes = json['transcodes'];
    final l$phashes = json['phashes'];
    final l$interactiveHeatmapsSpeeds = json['interactiveHeatmapsSpeeds'];
    final l$imageThumbnails = json['imageThumbnails'];
    final l$clipPreviews = json['clipPreviews'];
    final l$$__typename = json['__typename'];
    return Query$TasksConfiguration$configuration$defaults$generate(
      covers: (l$covers as bool?),
      sprites: (l$sprites as bool?),
      previews: (l$previews as bool?),
      imagePreviews: (l$imagePreviews as bool?),
      markers: (l$markers as bool?),
      markerImagePreviews: (l$markerImagePreviews as bool?),
      markerScreenshots: (l$markerScreenshots as bool?),
      transcodes: (l$transcodes as bool?),
      phashes: (l$phashes as bool?),
      interactiveHeatmapsSpeeds: (l$interactiveHeatmapsSpeeds as bool?),
      imageThumbnails: (l$imageThumbnails as bool?),
      clipPreviews: (l$clipPreviews as bool?),
      $__typename: (l$$__typename as String),
    );
  }

  final bool? covers;

  final bool? sprites;

  final bool? previews;

  final bool? imagePreviews;

  final bool? markers;

  final bool? markerImagePreviews;

  final bool? markerScreenshots;

  final bool? transcodes;

  final bool? phashes;

  final bool? interactiveHeatmapsSpeeds;

  final bool? imageThumbnails;

  final bool? clipPreviews;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$covers = covers;
    _resultData['covers'] = l$covers;
    final l$sprites = sprites;
    _resultData['sprites'] = l$sprites;
    final l$previews = previews;
    _resultData['previews'] = l$previews;
    final l$imagePreviews = imagePreviews;
    _resultData['imagePreviews'] = l$imagePreviews;
    final l$markers = markers;
    _resultData['markers'] = l$markers;
    final l$markerImagePreviews = markerImagePreviews;
    _resultData['markerImagePreviews'] = l$markerImagePreviews;
    final l$markerScreenshots = markerScreenshots;
    _resultData['markerScreenshots'] = l$markerScreenshots;
    final l$transcodes = transcodes;
    _resultData['transcodes'] = l$transcodes;
    final l$phashes = phashes;
    _resultData['phashes'] = l$phashes;
    final l$interactiveHeatmapsSpeeds = interactiveHeatmapsSpeeds;
    _resultData['interactiveHeatmapsSpeeds'] = l$interactiveHeatmapsSpeeds;
    final l$imageThumbnails = imageThumbnails;
    _resultData['imageThumbnails'] = l$imageThumbnails;
    final l$clipPreviews = clipPreviews;
    _resultData['clipPreviews'] = l$clipPreviews;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$covers = covers;
    final l$sprites = sprites;
    final l$previews = previews;
    final l$imagePreviews = imagePreviews;
    final l$markers = markers;
    final l$markerImagePreviews = markerImagePreviews;
    final l$markerScreenshots = markerScreenshots;
    final l$transcodes = transcodes;
    final l$phashes = phashes;
    final l$interactiveHeatmapsSpeeds = interactiveHeatmapsSpeeds;
    final l$imageThumbnails = imageThumbnails;
    final l$clipPreviews = clipPreviews;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$covers,
      l$sprites,
      l$previews,
      l$imagePreviews,
      l$markers,
      l$markerImagePreviews,
      l$markerScreenshots,
      l$transcodes,
      l$phashes,
      l$interactiveHeatmapsSpeeds,
      l$imageThumbnails,
      l$clipPreviews,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$TasksConfiguration$configuration$defaults$generate ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$covers = covers;
    final lOther$covers = other.covers;
    if (l$covers != lOther$covers) {
      return false;
    }
    final l$sprites = sprites;
    final lOther$sprites = other.sprites;
    if (l$sprites != lOther$sprites) {
      return false;
    }
    final l$previews = previews;
    final lOther$previews = other.previews;
    if (l$previews != lOther$previews) {
      return false;
    }
    final l$imagePreviews = imagePreviews;
    final lOther$imagePreviews = other.imagePreviews;
    if (l$imagePreviews != lOther$imagePreviews) {
      return false;
    }
    final l$markers = markers;
    final lOther$markers = other.markers;
    if (l$markers != lOther$markers) {
      return false;
    }
    final l$markerImagePreviews = markerImagePreviews;
    final lOther$markerImagePreviews = other.markerImagePreviews;
    if (l$markerImagePreviews != lOther$markerImagePreviews) {
      return false;
    }
    final l$markerScreenshots = markerScreenshots;
    final lOther$markerScreenshots = other.markerScreenshots;
    if (l$markerScreenshots != lOther$markerScreenshots) {
      return false;
    }
    final l$transcodes = transcodes;
    final lOther$transcodes = other.transcodes;
    if (l$transcodes != lOther$transcodes) {
      return false;
    }
    final l$phashes = phashes;
    final lOther$phashes = other.phashes;
    if (l$phashes != lOther$phashes) {
      return false;
    }
    final l$interactiveHeatmapsSpeeds = interactiveHeatmapsSpeeds;
    final lOther$interactiveHeatmapsSpeeds = other.interactiveHeatmapsSpeeds;
    if (l$interactiveHeatmapsSpeeds != lOther$interactiveHeatmapsSpeeds) {
      return false;
    }
    final l$imageThumbnails = imageThumbnails;
    final lOther$imageThumbnails = other.imageThumbnails;
    if (l$imageThumbnails != lOther$imageThumbnails) {
      return false;
    }
    final l$clipPreviews = clipPreviews;
    final lOther$clipPreviews = other.clipPreviews;
    if (l$clipPreviews != lOther$clipPreviews) {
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

extension UtilityExtension$Query$TasksConfiguration$configuration$defaults$generate
    on Query$TasksConfiguration$configuration$defaults$generate {
  CopyWith$Query$TasksConfiguration$configuration$defaults$generate<
    Query$TasksConfiguration$configuration$defaults$generate
  >
  get copyWith =>
      CopyWith$Query$TasksConfiguration$configuration$defaults$generate(
        this,
        (i) => i,
      );
}

abstract class CopyWith$Query$TasksConfiguration$configuration$defaults$generate<
  TRes
> {
  factory CopyWith$Query$TasksConfiguration$configuration$defaults$generate(
    Query$TasksConfiguration$configuration$defaults$generate instance,
    TRes Function(Query$TasksConfiguration$configuration$defaults$generate)
    then,
  ) = _CopyWithImpl$Query$TasksConfiguration$configuration$defaults$generate;

  factory CopyWith$Query$TasksConfiguration$configuration$defaults$generate.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$TasksConfiguration$configuration$defaults$generate;

  TRes call({
    bool? covers,
    bool? sprites,
    bool? previews,
    bool? imagePreviews,
    bool? markers,
    bool? markerImagePreviews,
    bool? markerScreenshots,
    bool? transcodes,
    bool? phashes,
    bool? interactiveHeatmapsSpeeds,
    bool? imageThumbnails,
    bool? clipPreviews,
    String? $__typename,
  });
}

class _CopyWithImpl$Query$TasksConfiguration$configuration$defaults$generate<
  TRes
>
    implements
        CopyWith$Query$TasksConfiguration$configuration$defaults$generate<
          TRes
        > {
  _CopyWithImpl$Query$TasksConfiguration$configuration$defaults$generate(
    this._instance,
    this._then,
  );

  final Query$TasksConfiguration$configuration$defaults$generate _instance;

  final TRes Function(Query$TasksConfiguration$configuration$defaults$generate)
  _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? covers = _undefined,
    Object? sprites = _undefined,
    Object? previews = _undefined,
    Object? imagePreviews = _undefined,
    Object? markers = _undefined,
    Object? markerImagePreviews = _undefined,
    Object? markerScreenshots = _undefined,
    Object? transcodes = _undefined,
    Object? phashes = _undefined,
    Object? interactiveHeatmapsSpeeds = _undefined,
    Object? imageThumbnails = _undefined,
    Object? clipPreviews = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$TasksConfiguration$configuration$defaults$generate(
      covers: covers == _undefined ? _instance.covers : (covers as bool?),
      sprites: sprites == _undefined ? _instance.sprites : (sprites as bool?),
      previews: previews == _undefined
          ? _instance.previews
          : (previews as bool?),
      imagePreviews: imagePreviews == _undefined
          ? _instance.imagePreviews
          : (imagePreviews as bool?),
      markers: markers == _undefined ? _instance.markers : (markers as bool?),
      markerImagePreviews: markerImagePreviews == _undefined
          ? _instance.markerImagePreviews
          : (markerImagePreviews as bool?),
      markerScreenshots: markerScreenshots == _undefined
          ? _instance.markerScreenshots
          : (markerScreenshots as bool?),
      transcodes: transcodes == _undefined
          ? _instance.transcodes
          : (transcodes as bool?),
      phashes: phashes == _undefined ? _instance.phashes : (phashes as bool?),
      interactiveHeatmapsSpeeds: interactiveHeatmapsSpeeds == _undefined
          ? _instance.interactiveHeatmapsSpeeds
          : (interactiveHeatmapsSpeeds as bool?),
      imageThumbnails: imageThumbnails == _undefined
          ? _instance.imageThumbnails
          : (imageThumbnails as bool?),
      clipPreviews: clipPreviews == _undefined
          ? _instance.clipPreviews
          : (clipPreviews as bool?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$TasksConfiguration$configuration$defaults$generate<
  TRes
>
    implements
        CopyWith$Query$TasksConfiguration$configuration$defaults$generate<
          TRes
        > {
  _CopyWithStubImpl$Query$TasksConfiguration$configuration$defaults$generate(
    this._res,
  );

  TRes _res;

  call({
    bool? covers,
    bool? sprites,
    bool? previews,
    bool? imagePreviews,
    bool? markers,
    bool? markerImagePreviews,
    bool? markerScreenshots,
    bool? transcodes,
    bool? phashes,
    bool? interactiveHeatmapsSpeeds,
    bool? imageThumbnails,
    bool? clipPreviews,
    String? $__typename,
  }) => _res;
}

class Variables$Mutation$TasksScan {
  factory Variables$Mutation$TasksScan({
    required Input$ScanMetadataInput input,
  }) => Variables$Mutation$TasksScan._({r'input': input});

  Variables$Mutation$TasksScan._(this._$data);

  factory Variables$Mutation$TasksScan.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$ScanMetadataInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$TasksScan._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$ScanMetadataInput get input =>
      (_$data['input'] as Input$ScanMetadataInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$TasksScan<Variables$Mutation$TasksScan>
  get copyWith => CopyWith$Variables$Mutation$TasksScan(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$TasksScan ||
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

abstract class CopyWith$Variables$Mutation$TasksScan<TRes> {
  factory CopyWith$Variables$Mutation$TasksScan(
    Variables$Mutation$TasksScan instance,
    TRes Function(Variables$Mutation$TasksScan) then,
  ) = _CopyWithImpl$Variables$Mutation$TasksScan;

  factory CopyWith$Variables$Mutation$TasksScan.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$TasksScan;

  TRes call({Input$ScanMetadataInput? input});
}

class _CopyWithImpl$Variables$Mutation$TasksScan<TRes>
    implements CopyWith$Variables$Mutation$TasksScan<TRes> {
  _CopyWithImpl$Variables$Mutation$TasksScan(this._instance, this._then);

  final Variables$Mutation$TasksScan _instance;

  final TRes Function(Variables$Mutation$TasksScan) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$TasksScan._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$ScanMetadataInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$TasksScan<TRes>
    implements CopyWith$Variables$Mutation$TasksScan<TRes> {
  _CopyWithStubImpl$Variables$Mutation$TasksScan(this._res);

  TRes _res;

  call({Input$ScanMetadataInput? input}) => _res;
}

class Mutation$TasksScan {
  Mutation$TasksScan({
    required this.metadataScan,
    this.$__typename = 'Mutation',
  });

  factory Mutation$TasksScan.fromJson(Map<String, dynamic> json) {
    final l$metadataScan = json['metadataScan'];
    final l$$__typename = json['__typename'];
    return Mutation$TasksScan(
      metadataScan: (l$metadataScan as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String metadataScan;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$metadataScan = metadataScan;
    _resultData['metadataScan'] = l$metadataScan;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$metadataScan = metadataScan;
    final l$$__typename = $__typename;
    return Object.hashAll([l$metadataScan, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$TasksScan || runtimeType != other.runtimeType) {
      return false;
    }
    final l$metadataScan = metadataScan;
    final lOther$metadataScan = other.metadataScan;
    if (l$metadataScan != lOther$metadataScan) {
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

extension UtilityExtension$Mutation$TasksScan on Mutation$TasksScan {
  CopyWith$Mutation$TasksScan<Mutation$TasksScan> get copyWith =>
      CopyWith$Mutation$TasksScan(this, (i) => i);
}

abstract class CopyWith$Mutation$TasksScan<TRes> {
  factory CopyWith$Mutation$TasksScan(
    Mutation$TasksScan instance,
    TRes Function(Mutation$TasksScan) then,
  ) = _CopyWithImpl$Mutation$TasksScan;

  factory CopyWith$Mutation$TasksScan.stub(TRes res) =
      _CopyWithStubImpl$Mutation$TasksScan;

  TRes call({String? metadataScan, String? $__typename});
}

class _CopyWithImpl$Mutation$TasksScan<TRes>
    implements CopyWith$Mutation$TasksScan<TRes> {
  _CopyWithImpl$Mutation$TasksScan(this._instance, this._then);

  final Mutation$TasksScan _instance;

  final TRes Function(Mutation$TasksScan) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? metadataScan = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$TasksScan(
      metadataScan: metadataScan == _undefined || metadataScan == null
          ? _instance.metadataScan
          : (metadataScan as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Mutation$TasksScan<TRes>
    implements CopyWith$Mutation$TasksScan<TRes> {
  _CopyWithStubImpl$Mutation$TasksScan(this._res);

  TRes _res;

  call({String? metadataScan, String? $__typename}) => _res;
}

const documentNodeMutationTasksScan = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'TasksScan'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'ScanMetadataInput'),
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
            name: NameNode(value: 'metadataScan'),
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
Mutation$TasksScan _parserFn$Mutation$TasksScan(Map<String, dynamic> data) =>
    Mutation$TasksScan.fromJson(data);
typedef OnMutationCompleted$Mutation$TasksScan = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$TasksScan?,
);

class Options$Mutation$TasksScan
    extends graphql.MutationOptions<Mutation$TasksScan> {
  Options$Mutation$TasksScan({
    String? operationName,
    required Variables$Mutation$TasksScan variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$TasksScan? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$TasksScan? onCompleted,
    graphql.OnMutationUpdate<Mutation$TasksScan>? update,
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
                 data == null ? null : _parserFn$Mutation$TasksScan(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationTasksScan,
         parserFn: _parserFn$Mutation$TasksScan,
       );

  final OnMutationCompleted$Mutation$TasksScan? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$TasksScan
    extends graphql.WatchQueryOptions<Mutation$TasksScan> {
  WatchOptions$Mutation$TasksScan({
    String? operationName,
    required Variables$Mutation$TasksScan variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$TasksScan? typedOptimisticResult,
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
         document: documentNodeMutationTasksScan,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$TasksScan,
       );
}

extension ClientExtension$Mutation$TasksScan on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$TasksScan>> mutate$TasksScan(
    Options$Mutation$TasksScan options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$TasksScan> watchMutation$TasksScan(
    WatchOptions$Mutation$TasksScan options,
  ) => this.watchMutation(options);
}

class Mutation$TasksScan$HookResult {
  Mutation$TasksScan$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$TasksScan runMutation;

  final graphql.QueryResult<Mutation$TasksScan> result;
}

Mutation$TasksScan$HookResult useMutation$TasksScan([
  WidgetOptions$Mutation$TasksScan? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$TasksScan(),
  );
  return Mutation$TasksScan$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$TasksScan> useWatchMutation$TasksScan(
  WatchOptions$Mutation$TasksScan options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$TasksScan
    extends graphql.MutationOptions<Mutation$TasksScan> {
  WidgetOptions$Mutation$TasksScan({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$TasksScan? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$TasksScan? onCompleted,
    graphql.OnMutationUpdate<Mutation$TasksScan>? update,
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
                 data == null ? null : _parserFn$Mutation$TasksScan(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationTasksScan,
         parserFn: _parserFn$Mutation$TasksScan,
       );

  final OnMutationCompleted$Mutation$TasksScan? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$TasksScan =
    graphql.MultiSourceResult<Mutation$TasksScan> Function(
      Variables$Mutation$TasksScan, {
      Object? optimisticResult,
      Mutation$TasksScan? typedOptimisticResult,
    });
typedef Builder$Mutation$TasksScan = widgets.Widget Function(
  RunMutation$Mutation$TasksScan,
  graphql.QueryResult<Mutation$TasksScan>?,
);

class Mutation$TasksScan$Widget
    extends graphql_flutter.Mutation<Mutation$TasksScan> {
  Mutation$TasksScan$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$TasksScan? options,
    required Builder$Mutation$TasksScan builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$TasksScan(),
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

class Variables$Mutation$TasksGenerate {
  factory Variables$Mutation$TasksGenerate({
    required Input$GenerateMetadataInput input,
  }) => Variables$Mutation$TasksGenerate._({r'input': input});

  Variables$Mutation$TasksGenerate._(this._$data);

  factory Variables$Mutation$TasksGenerate.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$GenerateMetadataInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$TasksGenerate._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$GenerateMetadataInput get input =>
      (_$data['input'] as Input$GenerateMetadataInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$TasksGenerate<Variables$Mutation$TasksGenerate>
  get copyWith => CopyWith$Variables$Mutation$TasksGenerate(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$TasksGenerate ||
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

abstract class CopyWith$Variables$Mutation$TasksGenerate<TRes> {
  factory CopyWith$Variables$Mutation$TasksGenerate(
    Variables$Mutation$TasksGenerate instance,
    TRes Function(Variables$Mutation$TasksGenerate) then,
  ) = _CopyWithImpl$Variables$Mutation$TasksGenerate;

  factory CopyWith$Variables$Mutation$TasksGenerate.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$TasksGenerate;

  TRes call({Input$GenerateMetadataInput? input});
}

class _CopyWithImpl$Variables$Mutation$TasksGenerate<TRes>
    implements CopyWith$Variables$Mutation$TasksGenerate<TRes> {
  _CopyWithImpl$Variables$Mutation$TasksGenerate(this._instance, this._then);

  final Variables$Mutation$TasksGenerate _instance;

  final TRes Function(Variables$Mutation$TasksGenerate) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$TasksGenerate._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$GenerateMetadataInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$TasksGenerate<TRes>
    implements CopyWith$Variables$Mutation$TasksGenerate<TRes> {
  _CopyWithStubImpl$Variables$Mutation$TasksGenerate(this._res);

  TRes _res;

  call({Input$GenerateMetadataInput? input}) => _res;
}

class Mutation$TasksGenerate {
  Mutation$TasksGenerate({
    required this.metadataGenerate,
    this.$__typename = 'Mutation',
  });

  factory Mutation$TasksGenerate.fromJson(Map<String, dynamic> json) {
    final l$metadataGenerate = json['metadataGenerate'];
    final l$$__typename = json['__typename'];
    return Mutation$TasksGenerate(
      metadataGenerate: (l$metadataGenerate as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String metadataGenerate;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$metadataGenerate = metadataGenerate;
    _resultData['metadataGenerate'] = l$metadataGenerate;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$metadataGenerate = metadataGenerate;
    final l$$__typename = $__typename;
    return Object.hashAll([l$metadataGenerate, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$TasksGenerate || runtimeType != other.runtimeType) {
      return false;
    }
    final l$metadataGenerate = metadataGenerate;
    final lOther$metadataGenerate = other.metadataGenerate;
    if (l$metadataGenerate != lOther$metadataGenerate) {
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

extension UtilityExtension$Mutation$TasksGenerate on Mutation$TasksGenerate {
  CopyWith$Mutation$TasksGenerate<Mutation$TasksGenerate> get copyWith =>
      CopyWith$Mutation$TasksGenerate(this, (i) => i);
}

abstract class CopyWith$Mutation$TasksGenerate<TRes> {
  factory CopyWith$Mutation$TasksGenerate(
    Mutation$TasksGenerate instance,
    TRes Function(Mutation$TasksGenerate) then,
  ) = _CopyWithImpl$Mutation$TasksGenerate;

  factory CopyWith$Mutation$TasksGenerate.stub(TRes res) =
      _CopyWithStubImpl$Mutation$TasksGenerate;

  TRes call({String? metadataGenerate, String? $__typename});
}

class _CopyWithImpl$Mutation$TasksGenerate<TRes>
    implements CopyWith$Mutation$TasksGenerate<TRes> {
  _CopyWithImpl$Mutation$TasksGenerate(this._instance, this._then);

  final Mutation$TasksGenerate _instance;

  final TRes Function(Mutation$TasksGenerate) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? metadataGenerate = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$TasksGenerate(
      metadataGenerate:
          metadataGenerate == _undefined || metadataGenerate == null
          ? _instance.metadataGenerate
          : (metadataGenerate as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Mutation$TasksGenerate<TRes>
    implements CopyWith$Mutation$TasksGenerate<TRes> {
  _CopyWithStubImpl$Mutation$TasksGenerate(this._res);

  TRes _res;

  call({String? metadataGenerate, String? $__typename}) => _res;
}

const documentNodeMutationTasksGenerate = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'TasksGenerate'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'GenerateMetadataInput'),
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
            name: NameNode(value: 'metadataGenerate'),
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
Mutation$TasksGenerate _parserFn$Mutation$TasksGenerate(
  Map<String, dynamic> data,
) => Mutation$TasksGenerate.fromJson(data);
typedef OnMutationCompleted$Mutation$TasksGenerate = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$TasksGenerate?,
);

class Options$Mutation$TasksGenerate
    extends graphql.MutationOptions<Mutation$TasksGenerate> {
  Options$Mutation$TasksGenerate({
    String? operationName,
    required Variables$Mutation$TasksGenerate variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$TasksGenerate? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$TasksGenerate? onCompleted,
    graphql.OnMutationUpdate<Mutation$TasksGenerate>? update,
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
                 data == null ? null : _parserFn$Mutation$TasksGenerate(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationTasksGenerate,
         parserFn: _parserFn$Mutation$TasksGenerate,
       );

  final OnMutationCompleted$Mutation$TasksGenerate? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$TasksGenerate
    extends graphql.WatchQueryOptions<Mutation$TasksGenerate> {
  WatchOptions$Mutation$TasksGenerate({
    String? operationName,
    required Variables$Mutation$TasksGenerate variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$TasksGenerate? typedOptimisticResult,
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
         document: documentNodeMutationTasksGenerate,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$TasksGenerate,
       );
}

extension ClientExtension$Mutation$TasksGenerate on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$TasksGenerate>> mutate$TasksGenerate(
    Options$Mutation$TasksGenerate options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$TasksGenerate> watchMutation$TasksGenerate(
    WatchOptions$Mutation$TasksGenerate options,
  ) => this.watchMutation(options);
}

class Mutation$TasksGenerate$HookResult {
  Mutation$TasksGenerate$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$TasksGenerate runMutation;

  final graphql.QueryResult<Mutation$TasksGenerate> result;
}

Mutation$TasksGenerate$HookResult useMutation$TasksGenerate([
  WidgetOptions$Mutation$TasksGenerate? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$TasksGenerate(),
  );
  return Mutation$TasksGenerate$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$TasksGenerate> useWatchMutation$TasksGenerate(
  WatchOptions$Mutation$TasksGenerate options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$TasksGenerate
    extends graphql.MutationOptions<Mutation$TasksGenerate> {
  WidgetOptions$Mutation$TasksGenerate({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$TasksGenerate? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$TasksGenerate? onCompleted,
    graphql.OnMutationUpdate<Mutation$TasksGenerate>? update,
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
                 data == null ? null : _parserFn$Mutation$TasksGenerate(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationTasksGenerate,
         parserFn: _parserFn$Mutation$TasksGenerate,
       );

  final OnMutationCompleted$Mutation$TasksGenerate? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$TasksGenerate =
    graphql.MultiSourceResult<Mutation$TasksGenerate> Function(
      Variables$Mutation$TasksGenerate, {
      Object? optimisticResult,
      Mutation$TasksGenerate? typedOptimisticResult,
    });
typedef Builder$Mutation$TasksGenerate = widgets.Widget Function(
  RunMutation$Mutation$TasksGenerate,
  graphql.QueryResult<Mutation$TasksGenerate>?,
);

class Mutation$TasksGenerate$Widget
    extends graphql_flutter.Mutation<Mutation$TasksGenerate> {
  Mutation$TasksGenerate$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$TasksGenerate? options,
    required Builder$Mutation$TasksGenerate builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$TasksGenerate(),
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

class Variables$Mutation$TasksAutoTag {
  factory Variables$Mutation$TasksAutoTag({
    required Input$AutoTagMetadataInput input,
  }) => Variables$Mutation$TasksAutoTag._({r'input': input});

  Variables$Mutation$TasksAutoTag._(this._$data);

  factory Variables$Mutation$TasksAutoTag.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$AutoTagMetadataInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$TasksAutoTag._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$AutoTagMetadataInput get input =>
      (_$data['input'] as Input$AutoTagMetadataInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$TasksAutoTag<Variables$Mutation$TasksAutoTag>
  get copyWith => CopyWith$Variables$Mutation$TasksAutoTag(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$TasksAutoTag ||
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

abstract class CopyWith$Variables$Mutation$TasksAutoTag<TRes> {
  factory CopyWith$Variables$Mutation$TasksAutoTag(
    Variables$Mutation$TasksAutoTag instance,
    TRes Function(Variables$Mutation$TasksAutoTag) then,
  ) = _CopyWithImpl$Variables$Mutation$TasksAutoTag;

  factory CopyWith$Variables$Mutation$TasksAutoTag.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$TasksAutoTag;

  TRes call({Input$AutoTagMetadataInput? input});
}

class _CopyWithImpl$Variables$Mutation$TasksAutoTag<TRes>
    implements CopyWith$Variables$Mutation$TasksAutoTag<TRes> {
  _CopyWithImpl$Variables$Mutation$TasksAutoTag(this._instance, this._then);

  final Variables$Mutation$TasksAutoTag _instance;

  final TRes Function(Variables$Mutation$TasksAutoTag) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$TasksAutoTag._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$AutoTagMetadataInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$TasksAutoTag<TRes>
    implements CopyWith$Variables$Mutation$TasksAutoTag<TRes> {
  _CopyWithStubImpl$Variables$Mutation$TasksAutoTag(this._res);

  TRes _res;

  call({Input$AutoTagMetadataInput? input}) => _res;
}

class Mutation$TasksAutoTag {
  Mutation$TasksAutoTag({
    required this.metadataAutoTag,
    this.$__typename = 'Mutation',
  });

  factory Mutation$TasksAutoTag.fromJson(Map<String, dynamic> json) {
    final l$metadataAutoTag = json['metadataAutoTag'];
    final l$$__typename = json['__typename'];
    return Mutation$TasksAutoTag(
      metadataAutoTag: (l$metadataAutoTag as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String metadataAutoTag;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$metadataAutoTag = metadataAutoTag;
    _resultData['metadataAutoTag'] = l$metadataAutoTag;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$metadataAutoTag = metadataAutoTag;
    final l$$__typename = $__typename;
    return Object.hashAll([l$metadataAutoTag, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$TasksAutoTag || runtimeType != other.runtimeType) {
      return false;
    }
    final l$metadataAutoTag = metadataAutoTag;
    final lOther$metadataAutoTag = other.metadataAutoTag;
    if (l$metadataAutoTag != lOther$metadataAutoTag) {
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

extension UtilityExtension$Mutation$TasksAutoTag on Mutation$TasksAutoTag {
  CopyWith$Mutation$TasksAutoTag<Mutation$TasksAutoTag> get copyWith =>
      CopyWith$Mutation$TasksAutoTag(this, (i) => i);
}

abstract class CopyWith$Mutation$TasksAutoTag<TRes> {
  factory CopyWith$Mutation$TasksAutoTag(
    Mutation$TasksAutoTag instance,
    TRes Function(Mutation$TasksAutoTag) then,
  ) = _CopyWithImpl$Mutation$TasksAutoTag;

  factory CopyWith$Mutation$TasksAutoTag.stub(TRes res) =
      _CopyWithStubImpl$Mutation$TasksAutoTag;

  TRes call({String? metadataAutoTag, String? $__typename});
}

class _CopyWithImpl$Mutation$TasksAutoTag<TRes>
    implements CopyWith$Mutation$TasksAutoTag<TRes> {
  _CopyWithImpl$Mutation$TasksAutoTag(this._instance, this._then);

  final Mutation$TasksAutoTag _instance;

  final TRes Function(Mutation$TasksAutoTag) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? metadataAutoTag = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$TasksAutoTag(
      metadataAutoTag: metadataAutoTag == _undefined || metadataAutoTag == null
          ? _instance.metadataAutoTag
          : (metadataAutoTag as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Mutation$TasksAutoTag<TRes>
    implements CopyWith$Mutation$TasksAutoTag<TRes> {
  _CopyWithStubImpl$Mutation$TasksAutoTag(this._res);

  TRes _res;

  call({String? metadataAutoTag, String? $__typename}) => _res;
}

const documentNodeMutationTasksAutoTag = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'TasksAutoTag'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'AutoTagMetadataInput'),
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
            name: NameNode(value: 'metadataAutoTag'),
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
Mutation$TasksAutoTag _parserFn$Mutation$TasksAutoTag(
  Map<String, dynamic> data,
) => Mutation$TasksAutoTag.fromJson(data);
typedef OnMutationCompleted$Mutation$TasksAutoTag = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$TasksAutoTag?,
);

class Options$Mutation$TasksAutoTag
    extends graphql.MutationOptions<Mutation$TasksAutoTag> {
  Options$Mutation$TasksAutoTag({
    String? operationName,
    required Variables$Mutation$TasksAutoTag variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$TasksAutoTag? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$TasksAutoTag? onCompleted,
    graphql.OnMutationUpdate<Mutation$TasksAutoTag>? update,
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
                 data == null ? null : _parserFn$Mutation$TasksAutoTag(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationTasksAutoTag,
         parserFn: _parserFn$Mutation$TasksAutoTag,
       );

  final OnMutationCompleted$Mutation$TasksAutoTag? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$TasksAutoTag
    extends graphql.WatchQueryOptions<Mutation$TasksAutoTag> {
  WatchOptions$Mutation$TasksAutoTag({
    String? operationName,
    required Variables$Mutation$TasksAutoTag variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$TasksAutoTag? typedOptimisticResult,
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
         document: documentNodeMutationTasksAutoTag,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$TasksAutoTag,
       );
}

extension ClientExtension$Mutation$TasksAutoTag on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$TasksAutoTag>> mutate$TasksAutoTag(
    Options$Mutation$TasksAutoTag options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$TasksAutoTag> watchMutation$TasksAutoTag(
    WatchOptions$Mutation$TasksAutoTag options,
  ) => this.watchMutation(options);
}

class Mutation$TasksAutoTag$HookResult {
  Mutation$TasksAutoTag$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$TasksAutoTag runMutation;

  final graphql.QueryResult<Mutation$TasksAutoTag> result;
}

Mutation$TasksAutoTag$HookResult useMutation$TasksAutoTag([
  WidgetOptions$Mutation$TasksAutoTag? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$TasksAutoTag(),
  );
  return Mutation$TasksAutoTag$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$TasksAutoTag> useWatchMutation$TasksAutoTag(
  WatchOptions$Mutation$TasksAutoTag options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$TasksAutoTag
    extends graphql.MutationOptions<Mutation$TasksAutoTag> {
  WidgetOptions$Mutation$TasksAutoTag({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$TasksAutoTag? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$TasksAutoTag? onCompleted,
    graphql.OnMutationUpdate<Mutation$TasksAutoTag>? update,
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
                 data == null ? null : _parserFn$Mutation$TasksAutoTag(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationTasksAutoTag,
         parserFn: _parserFn$Mutation$TasksAutoTag,
       );

  final OnMutationCompleted$Mutation$TasksAutoTag? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$TasksAutoTag =
    graphql.MultiSourceResult<Mutation$TasksAutoTag> Function(
      Variables$Mutation$TasksAutoTag, {
      Object? optimisticResult,
      Mutation$TasksAutoTag? typedOptimisticResult,
    });
typedef Builder$Mutation$TasksAutoTag = widgets.Widget Function(
  RunMutation$Mutation$TasksAutoTag,
  graphql.QueryResult<Mutation$TasksAutoTag>?,
);

class Mutation$TasksAutoTag$Widget
    extends graphql_flutter.Mutation<Mutation$TasksAutoTag> {
  Mutation$TasksAutoTag$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$TasksAutoTag? options,
    required Builder$Mutation$TasksAutoTag builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$TasksAutoTag(),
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

class Variables$Mutation$TasksClean {
  factory Variables$Mutation$TasksClean({
    required Input$CleanMetadataInput input,
  }) => Variables$Mutation$TasksClean._({r'input': input});

  Variables$Mutation$TasksClean._(this._$data);

  factory Variables$Mutation$TasksClean.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$CleanMetadataInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$TasksClean._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$CleanMetadataInput get input =>
      (_$data['input'] as Input$CleanMetadataInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$TasksClean<Variables$Mutation$TasksClean>
  get copyWith => CopyWith$Variables$Mutation$TasksClean(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$TasksClean ||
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

abstract class CopyWith$Variables$Mutation$TasksClean<TRes> {
  factory CopyWith$Variables$Mutation$TasksClean(
    Variables$Mutation$TasksClean instance,
    TRes Function(Variables$Mutation$TasksClean) then,
  ) = _CopyWithImpl$Variables$Mutation$TasksClean;

  factory CopyWith$Variables$Mutation$TasksClean.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$TasksClean;

  TRes call({Input$CleanMetadataInput? input});
}

class _CopyWithImpl$Variables$Mutation$TasksClean<TRes>
    implements CopyWith$Variables$Mutation$TasksClean<TRes> {
  _CopyWithImpl$Variables$Mutation$TasksClean(this._instance, this._then);

  final Variables$Mutation$TasksClean _instance;

  final TRes Function(Variables$Mutation$TasksClean) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$TasksClean._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$CleanMetadataInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$TasksClean<TRes>
    implements CopyWith$Variables$Mutation$TasksClean<TRes> {
  _CopyWithStubImpl$Variables$Mutation$TasksClean(this._res);

  TRes _res;

  call({Input$CleanMetadataInput? input}) => _res;
}

class Mutation$TasksClean {
  Mutation$TasksClean({
    required this.metadataClean,
    this.$__typename = 'Mutation',
  });

  factory Mutation$TasksClean.fromJson(Map<String, dynamic> json) {
    final l$metadataClean = json['metadataClean'];
    final l$$__typename = json['__typename'];
    return Mutation$TasksClean(
      metadataClean: (l$metadataClean as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String metadataClean;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$metadataClean = metadataClean;
    _resultData['metadataClean'] = l$metadataClean;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$metadataClean = metadataClean;
    final l$$__typename = $__typename;
    return Object.hashAll([l$metadataClean, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$TasksClean || runtimeType != other.runtimeType) {
      return false;
    }
    final l$metadataClean = metadataClean;
    final lOther$metadataClean = other.metadataClean;
    if (l$metadataClean != lOther$metadataClean) {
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

extension UtilityExtension$Mutation$TasksClean on Mutation$TasksClean {
  CopyWith$Mutation$TasksClean<Mutation$TasksClean> get copyWith =>
      CopyWith$Mutation$TasksClean(this, (i) => i);
}

abstract class CopyWith$Mutation$TasksClean<TRes> {
  factory CopyWith$Mutation$TasksClean(
    Mutation$TasksClean instance,
    TRes Function(Mutation$TasksClean) then,
  ) = _CopyWithImpl$Mutation$TasksClean;

  factory CopyWith$Mutation$TasksClean.stub(TRes res) =
      _CopyWithStubImpl$Mutation$TasksClean;

  TRes call({String? metadataClean, String? $__typename});
}

class _CopyWithImpl$Mutation$TasksClean<TRes>
    implements CopyWith$Mutation$TasksClean<TRes> {
  _CopyWithImpl$Mutation$TasksClean(this._instance, this._then);

  final Mutation$TasksClean _instance;

  final TRes Function(Mutation$TasksClean) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? metadataClean = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$TasksClean(
      metadataClean: metadataClean == _undefined || metadataClean == null
          ? _instance.metadataClean
          : (metadataClean as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Mutation$TasksClean<TRes>
    implements CopyWith$Mutation$TasksClean<TRes> {
  _CopyWithStubImpl$Mutation$TasksClean(this._res);

  TRes _res;

  call({String? metadataClean, String? $__typename}) => _res;
}

const documentNodeMutationTasksClean = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'TasksClean'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'CleanMetadataInput'),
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
            name: NameNode(value: 'metadataClean'),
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
Mutation$TasksClean _parserFn$Mutation$TasksClean(Map<String, dynamic> data) =>
    Mutation$TasksClean.fromJson(data);
typedef OnMutationCompleted$Mutation$TasksClean = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$TasksClean?,
);

class Options$Mutation$TasksClean
    extends graphql.MutationOptions<Mutation$TasksClean> {
  Options$Mutation$TasksClean({
    String? operationName,
    required Variables$Mutation$TasksClean variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$TasksClean? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$TasksClean? onCompleted,
    graphql.OnMutationUpdate<Mutation$TasksClean>? update,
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
                 data == null ? null : _parserFn$Mutation$TasksClean(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationTasksClean,
         parserFn: _parserFn$Mutation$TasksClean,
       );

  final OnMutationCompleted$Mutation$TasksClean? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$TasksClean
    extends graphql.WatchQueryOptions<Mutation$TasksClean> {
  WatchOptions$Mutation$TasksClean({
    String? operationName,
    required Variables$Mutation$TasksClean variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$TasksClean? typedOptimisticResult,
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
         document: documentNodeMutationTasksClean,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$TasksClean,
       );
}

extension ClientExtension$Mutation$TasksClean on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$TasksClean>> mutate$TasksClean(
    Options$Mutation$TasksClean options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$TasksClean> watchMutation$TasksClean(
    WatchOptions$Mutation$TasksClean options,
  ) => this.watchMutation(options);
}

class Mutation$TasksClean$HookResult {
  Mutation$TasksClean$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$TasksClean runMutation;

  final graphql.QueryResult<Mutation$TasksClean> result;
}

Mutation$TasksClean$HookResult useMutation$TasksClean([
  WidgetOptions$Mutation$TasksClean? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$TasksClean(),
  );
  return Mutation$TasksClean$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$TasksClean> useWatchMutation$TasksClean(
  WatchOptions$Mutation$TasksClean options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$TasksClean
    extends graphql.MutationOptions<Mutation$TasksClean> {
  WidgetOptions$Mutation$TasksClean({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$TasksClean? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$TasksClean? onCompleted,
    graphql.OnMutationUpdate<Mutation$TasksClean>? update,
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
                 data == null ? null : _parserFn$Mutation$TasksClean(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationTasksClean,
         parserFn: _parserFn$Mutation$TasksClean,
       );

  final OnMutationCompleted$Mutation$TasksClean? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$TasksClean =
    graphql.MultiSourceResult<Mutation$TasksClean> Function(
      Variables$Mutation$TasksClean, {
      Object? optimisticResult,
      Mutation$TasksClean? typedOptimisticResult,
    });
typedef Builder$Mutation$TasksClean = widgets.Widget Function(
  RunMutation$Mutation$TasksClean,
  graphql.QueryResult<Mutation$TasksClean>?,
);

class Mutation$TasksClean$Widget
    extends graphql_flutter.Mutation<Mutation$TasksClean> {
  Mutation$TasksClean$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$TasksClean? options,
    required Builder$Mutation$TasksClean builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$TasksClean(),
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

class Variables$Mutation$TasksStopJob {
  factory Variables$Mutation$TasksStopJob({required String id}) =>
      Variables$Mutation$TasksStopJob._({r'id': id});

  Variables$Mutation$TasksStopJob._(this._$data);

  factory Variables$Mutation$TasksStopJob.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    return Variables$Mutation$TasksStopJob._(result$data);
  }

  Map<String, dynamic> _$data;

  String get id => (_$data['id'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = l$id;
    return result$data;
  }

  CopyWith$Variables$Mutation$TasksStopJob<Variables$Mutation$TasksStopJob>
  get copyWith => CopyWith$Variables$Mutation$TasksStopJob(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$TasksStopJob ||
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

abstract class CopyWith$Variables$Mutation$TasksStopJob<TRes> {
  factory CopyWith$Variables$Mutation$TasksStopJob(
    Variables$Mutation$TasksStopJob instance,
    TRes Function(Variables$Mutation$TasksStopJob) then,
  ) = _CopyWithImpl$Variables$Mutation$TasksStopJob;

  factory CopyWith$Variables$Mutation$TasksStopJob.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$TasksStopJob;

  TRes call({String? id});
}

class _CopyWithImpl$Variables$Mutation$TasksStopJob<TRes>
    implements CopyWith$Variables$Mutation$TasksStopJob<TRes> {
  _CopyWithImpl$Variables$Mutation$TasksStopJob(this._instance, this._then);

  final Variables$Mutation$TasksStopJob _instance;

  final TRes Function(Variables$Mutation$TasksStopJob) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined}) => _then(
    Variables$Mutation$TasksStopJob._({
      ..._instance._$data,
      if (id != _undefined && id != null) 'id': (id as String),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$TasksStopJob<TRes>
    implements CopyWith$Variables$Mutation$TasksStopJob<TRes> {
  _CopyWithStubImpl$Variables$Mutation$TasksStopJob(this._res);

  TRes _res;

  call({String? id}) => _res;
}

class Mutation$TasksStopJob {
  Mutation$TasksStopJob({required this.stopJob, this.$__typename = 'Mutation'});

  factory Mutation$TasksStopJob.fromJson(Map<String, dynamic> json) {
    final l$stopJob = json['stopJob'];
    final l$$__typename = json['__typename'];
    return Mutation$TasksStopJob(
      stopJob: (l$stopJob as bool),
      $__typename: (l$$__typename as String),
    );
  }

  final bool stopJob;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$stopJob = stopJob;
    _resultData['stopJob'] = l$stopJob;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$stopJob = stopJob;
    final l$$__typename = $__typename;
    return Object.hashAll([l$stopJob, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$TasksStopJob || runtimeType != other.runtimeType) {
      return false;
    }
    final l$stopJob = stopJob;
    final lOther$stopJob = other.stopJob;
    if (l$stopJob != lOther$stopJob) {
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

extension UtilityExtension$Mutation$TasksStopJob on Mutation$TasksStopJob {
  CopyWith$Mutation$TasksStopJob<Mutation$TasksStopJob> get copyWith =>
      CopyWith$Mutation$TasksStopJob(this, (i) => i);
}

abstract class CopyWith$Mutation$TasksStopJob<TRes> {
  factory CopyWith$Mutation$TasksStopJob(
    Mutation$TasksStopJob instance,
    TRes Function(Mutation$TasksStopJob) then,
  ) = _CopyWithImpl$Mutation$TasksStopJob;

  factory CopyWith$Mutation$TasksStopJob.stub(TRes res) =
      _CopyWithStubImpl$Mutation$TasksStopJob;

  TRes call({bool? stopJob, String? $__typename});
}

class _CopyWithImpl$Mutation$TasksStopJob<TRes>
    implements CopyWith$Mutation$TasksStopJob<TRes> {
  _CopyWithImpl$Mutation$TasksStopJob(this._instance, this._then);

  final Mutation$TasksStopJob _instance;

  final TRes Function(Mutation$TasksStopJob) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? stopJob = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Mutation$TasksStopJob(
          stopJob: stopJob == _undefined || stopJob == null
              ? _instance.stopJob
              : (stopJob as bool),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Mutation$TasksStopJob<TRes>
    implements CopyWith$Mutation$TasksStopJob<TRes> {
  _CopyWithStubImpl$Mutation$TasksStopJob(this._res);

  TRes _res;

  call({bool? stopJob, String? $__typename}) => _res;
}

const documentNodeMutationTasksStopJob = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'TasksStopJob'),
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
            name: NameNode(value: 'stopJob'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'job_id'),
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
Mutation$TasksStopJob _parserFn$Mutation$TasksStopJob(
  Map<String, dynamic> data,
) => Mutation$TasksStopJob.fromJson(data);
typedef OnMutationCompleted$Mutation$TasksStopJob = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$TasksStopJob?,
);

class Options$Mutation$TasksStopJob
    extends graphql.MutationOptions<Mutation$TasksStopJob> {
  Options$Mutation$TasksStopJob({
    String? operationName,
    required Variables$Mutation$TasksStopJob variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$TasksStopJob? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$TasksStopJob? onCompleted,
    graphql.OnMutationUpdate<Mutation$TasksStopJob>? update,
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
                 data == null ? null : _parserFn$Mutation$TasksStopJob(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationTasksStopJob,
         parserFn: _parserFn$Mutation$TasksStopJob,
       );

  final OnMutationCompleted$Mutation$TasksStopJob? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$TasksStopJob
    extends graphql.WatchQueryOptions<Mutation$TasksStopJob> {
  WatchOptions$Mutation$TasksStopJob({
    String? operationName,
    required Variables$Mutation$TasksStopJob variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$TasksStopJob? typedOptimisticResult,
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
         document: documentNodeMutationTasksStopJob,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$TasksStopJob,
       );
}

extension ClientExtension$Mutation$TasksStopJob on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$TasksStopJob>> mutate$TasksStopJob(
    Options$Mutation$TasksStopJob options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$TasksStopJob> watchMutation$TasksStopJob(
    WatchOptions$Mutation$TasksStopJob options,
  ) => this.watchMutation(options);
}

class Mutation$TasksStopJob$HookResult {
  Mutation$TasksStopJob$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$TasksStopJob runMutation;

  final graphql.QueryResult<Mutation$TasksStopJob> result;
}

Mutation$TasksStopJob$HookResult useMutation$TasksStopJob([
  WidgetOptions$Mutation$TasksStopJob? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$TasksStopJob(),
  );
  return Mutation$TasksStopJob$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$TasksStopJob> useWatchMutation$TasksStopJob(
  WatchOptions$Mutation$TasksStopJob options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$TasksStopJob
    extends graphql.MutationOptions<Mutation$TasksStopJob> {
  WidgetOptions$Mutation$TasksStopJob({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$TasksStopJob? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$TasksStopJob? onCompleted,
    graphql.OnMutationUpdate<Mutation$TasksStopJob>? update,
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
                 data == null ? null : _parserFn$Mutation$TasksStopJob(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationTasksStopJob,
         parserFn: _parserFn$Mutation$TasksStopJob,
       );

  final OnMutationCompleted$Mutation$TasksStopJob? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$TasksStopJob =
    graphql.MultiSourceResult<Mutation$TasksStopJob> Function(
      Variables$Mutation$TasksStopJob, {
      Object? optimisticResult,
      Mutation$TasksStopJob? typedOptimisticResult,
    });
typedef Builder$Mutation$TasksStopJob = widgets.Widget Function(
  RunMutation$Mutation$TasksStopJob,
  graphql.QueryResult<Mutation$TasksStopJob>?,
);

class Mutation$TasksStopJob$Widget
    extends graphql_flutter.Mutation<Mutation$TasksStopJob> {
  Mutation$TasksStopJob$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$TasksStopJob? options,
    required Builder$Mutation$TasksStopJob builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$TasksStopJob(),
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

class Variables$Mutation$TasksSaveDefaults {
  factory Variables$Mutation$TasksSaveDefaults({
    required Map<String, dynamic> partial,
  }) => Variables$Mutation$TasksSaveDefaults._({r'partial': partial});

  Variables$Mutation$TasksSaveDefaults._(this._$data);

  factory Variables$Mutation$TasksSaveDefaults.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$partial = data['partial'];
    result$data['partial'] = mapFromJson(l$partial);
    return Variables$Mutation$TasksSaveDefaults._(result$data);
  }

  Map<String, dynamic> _$data;

  Map<String, dynamic> get partial =>
      (_$data['partial'] as Map<String, dynamic>);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$partial = partial;
    result$data['partial'] = mapToJson(l$partial);
    return result$data;
  }

  CopyWith$Variables$Mutation$TasksSaveDefaults<
    Variables$Mutation$TasksSaveDefaults
  >
  get copyWith => CopyWith$Variables$Mutation$TasksSaveDefaults(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$TasksSaveDefaults ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$partial = partial;
    final lOther$partial = other.partial;
    if (l$partial != lOther$partial) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$partial = partial;
    return Object.hashAll([l$partial]);
  }
}

abstract class CopyWith$Variables$Mutation$TasksSaveDefaults<TRes> {
  factory CopyWith$Variables$Mutation$TasksSaveDefaults(
    Variables$Mutation$TasksSaveDefaults instance,
    TRes Function(Variables$Mutation$TasksSaveDefaults) then,
  ) = _CopyWithImpl$Variables$Mutation$TasksSaveDefaults;

  factory CopyWith$Variables$Mutation$TasksSaveDefaults.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$TasksSaveDefaults;

  TRes call({Map<String, dynamic>? partial});
}

class _CopyWithImpl$Variables$Mutation$TasksSaveDefaults<TRes>
    implements CopyWith$Variables$Mutation$TasksSaveDefaults<TRes> {
  _CopyWithImpl$Variables$Mutation$TasksSaveDefaults(
    this._instance,
    this._then,
  );

  final Variables$Mutation$TasksSaveDefaults _instance;

  final TRes Function(Variables$Mutation$TasksSaveDefaults) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? partial = _undefined}) => _then(
    Variables$Mutation$TasksSaveDefaults._({
      ..._instance._$data,
      if (partial != _undefined && partial != null)
        'partial': (partial as Map<String, dynamic>),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$TasksSaveDefaults<TRes>
    implements CopyWith$Variables$Mutation$TasksSaveDefaults<TRes> {
  _CopyWithStubImpl$Variables$Mutation$TasksSaveDefaults(this._res);

  TRes _res;

  call({Map<String, dynamic>? partial}) => _res;
}

class Mutation$TasksSaveDefaults {
  Mutation$TasksSaveDefaults({
    required this.configureUI,
    this.$__typename = 'Mutation',
  });

  factory Mutation$TasksSaveDefaults.fromJson(Map<String, dynamic> json) {
    final l$configureUI = json['configureUI'];
    final l$$__typename = json['__typename'];
    return Mutation$TasksSaveDefaults(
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
    if (other is! Mutation$TasksSaveDefaults ||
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

extension UtilityExtension$Mutation$TasksSaveDefaults
    on Mutation$TasksSaveDefaults {
  CopyWith$Mutation$TasksSaveDefaults<Mutation$TasksSaveDefaults>
  get copyWith => CopyWith$Mutation$TasksSaveDefaults(this, (i) => i);
}

abstract class CopyWith$Mutation$TasksSaveDefaults<TRes> {
  factory CopyWith$Mutation$TasksSaveDefaults(
    Mutation$TasksSaveDefaults instance,
    TRes Function(Mutation$TasksSaveDefaults) then,
  ) = _CopyWithImpl$Mutation$TasksSaveDefaults;

  factory CopyWith$Mutation$TasksSaveDefaults.stub(TRes res) =
      _CopyWithStubImpl$Mutation$TasksSaveDefaults;

  TRes call({Map<String, dynamic>? configureUI, String? $__typename});
}

class _CopyWithImpl$Mutation$TasksSaveDefaults<TRes>
    implements CopyWith$Mutation$TasksSaveDefaults<TRes> {
  _CopyWithImpl$Mutation$TasksSaveDefaults(this._instance, this._then);

  final Mutation$TasksSaveDefaults _instance;

  final TRes Function(Mutation$TasksSaveDefaults) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? configureUI = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$TasksSaveDefaults(
      configureUI: configureUI == _undefined || configureUI == null
          ? _instance.configureUI
          : (configureUI as Map<String, dynamic>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Mutation$TasksSaveDefaults<TRes>
    implements CopyWith$Mutation$TasksSaveDefaults<TRes> {
  _CopyWithStubImpl$Mutation$TasksSaveDefaults(this._res);

  TRes _res;

  call({Map<String, dynamic>? configureUI, String? $__typename}) => _res;
}

const documentNodeMutationTasksSaveDefaults = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'TasksSaveDefaults'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'partial')),
          type: NamedTypeNode(name: NameNode(value: 'Map'), isNonNull: true),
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
                name: NameNode(value: 'partial'),
                value: VariableNode(name: NameNode(value: 'partial')),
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
Mutation$TasksSaveDefaults _parserFn$Mutation$TasksSaveDefaults(
  Map<String, dynamic> data,
) => Mutation$TasksSaveDefaults.fromJson(data);
typedef OnMutationCompleted$Mutation$TasksSaveDefaults =
    FutureOr<void> Function(Map<String, dynamic>?, Mutation$TasksSaveDefaults?);

class Options$Mutation$TasksSaveDefaults
    extends graphql.MutationOptions<Mutation$TasksSaveDefaults> {
  Options$Mutation$TasksSaveDefaults({
    String? operationName,
    required Variables$Mutation$TasksSaveDefaults variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$TasksSaveDefaults? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$TasksSaveDefaults? onCompleted,
    graphql.OnMutationUpdate<Mutation$TasksSaveDefaults>? update,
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
                     : _parserFn$Mutation$TasksSaveDefaults(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationTasksSaveDefaults,
         parserFn: _parserFn$Mutation$TasksSaveDefaults,
       );

  final OnMutationCompleted$Mutation$TasksSaveDefaults? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$TasksSaveDefaults
    extends graphql.WatchQueryOptions<Mutation$TasksSaveDefaults> {
  WatchOptions$Mutation$TasksSaveDefaults({
    String? operationName,
    required Variables$Mutation$TasksSaveDefaults variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$TasksSaveDefaults? typedOptimisticResult,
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
         document: documentNodeMutationTasksSaveDefaults,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$TasksSaveDefaults,
       );
}

extension ClientExtension$Mutation$TasksSaveDefaults on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$TasksSaveDefaults>>
  mutate$TasksSaveDefaults(Options$Mutation$TasksSaveDefaults options) async =>
      await this.mutate(options);

  graphql.ObservableQuery<Mutation$TasksSaveDefaults>
  watchMutation$TasksSaveDefaults(
    WatchOptions$Mutation$TasksSaveDefaults options,
  ) => this.watchMutation(options);
}

class Mutation$TasksSaveDefaults$HookResult {
  Mutation$TasksSaveDefaults$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$TasksSaveDefaults runMutation;

  final graphql.QueryResult<Mutation$TasksSaveDefaults> result;
}

Mutation$TasksSaveDefaults$HookResult useMutation$TasksSaveDefaults([
  WidgetOptions$Mutation$TasksSaveDefaults? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$TasksSaveDefaults(),
  );
  return Mutation$TasksSaveDefaults$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$TasksSaveDefaults>
useWatchMutation$TasksSaveDefaults(
  WatchOptions$Mutation$TasksSaveDefaults options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$TasksSaveDefaults
    extends graphql.MutationOptions<Mutation$TasksSaveDefaults> {
  WidgetOptions$Mutation$TasksSaveDefaults({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$TasksSaveDefaults? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$TasksSaveDefaults? onCompleted,
    graphql.OnMutationUpdate<Mutation$TasksSaveDefaults>? update,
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
                     : _parserFn$Mutation$TasksSaveDefaults(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationTasksSaveDefaults,
         parserFn: _parserFn$Mutation$TasksSaveDefaults,
       );

  final OnMutationCompleted$Mutation$TasksSaveDefaults? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$TasksSaveDefaults =
    graphql.MultiSourceResult<Mutation$TasksSaveDefaults> Function(
      Variables$Mutation$TasksSaveDefaults, {
      Object? optimisticResult,
      Mutation$TasksSaveDefaults? typedOptimisticResult,
    });
typedef Builder$Mutation$TasksSaveDefaults = widgets.Widget Function(
  RunMutation$Mutation$TasksSaveDefaults,
  graphql.QueryResult<Mutation$TasksSaveDefaults>?,
);

class Mutation$TasksSaveDefaults$Widget
    extends graphql_flutter.Mutation<Mutation$TasksSaveDefaults> {
  Mutation$TasksSaveDefaults$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$TasksSaveDefaults? options,
    required Builder$Mutation$TasksSaveDefaults builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$TasksSaveDefaults(),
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

class Variables$Query$TasksCountFiles {
  factory Variables$Query$TasksCountFiles({Input$FileFilterType? filter}) =>
      Variables$Query$TasksCountFiles._({
        if (filter != null) r'filter': filter,
      });

  Variables$Query$TasksCountFiles._(this._$data);

  factory Variables$Query$TasksCountFiles.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('filter')) {
      final l$filter = data['filter'];
      result$data['filter'] = l$filter == null
          ? null
          : Input$FileFilterType.fromJson((l$filter as Map<String, dynamic>));
    }
    return Variables$Query$TasksCountFiles._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$FileFilterType? get filter =>
      (_$data['filter'] as Input$FileFilterType?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('filter')) {
      final l$filter = filter;
      result$data['filter'] = l$filter?.toJson();
    }
    return result$data;
  }

  CopyWith$Variables$Query$TasksCountFiles<Variables$Query$TasksCountFiles>
  get copyWith => CopyWith$Variables$Query$TasksCountFiles(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$TasksCountFiles ||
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
    return true;
  }

  @override
  int get hashCode {
    final l$filter = filter;
    return Object.hashAll([_$data.containsKey('filter') ? l$filter : const {}]);
  }
}

abstract class CopyWith$Variables$Query$TasksCountFiles<TRes> {
  factory CopyWith$Variables$Query$TasksCountFiles(
    Variables$Query$TasksCountFiles instance,
    TRes Function(Variables$Query$TasksCountFiles) then,
  ) = _CopyWithImpl$Variables$Query$TasksCountFiles;

  factory CopyWith$Variables$Query$TasksCountFiles.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$TasksCountFiles;

  TRes call({Input$FileFilterType? filter});
}

class _CopyWithImpl$Variables$Query$TasksCountFiles<TRes>
    implements CopyWith$Variables$Query$TasksCountFiles<TRes> {
  _CopyWithImpl$Variables$Query$TasksCountFiles(this._instance, this._then);

  final Variables$Query$TasksCountFiles _instance;

  final TRes Function(Variables$Query$TasksCountFiles) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? filter = _undefined}) => _then(
    Variables$Query$TasksCountFiles._({
      ..._instance._$data,
      if (filter != _undefined) 'filter': (filter as Input$FileFilterType?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$TasksCountFiles<TRes>
    implements CopyWith$Variables$Query$TasksCountFiles<TRes> {
  _CopyWithStubImpl$Variables$Query$TasksCountFiles(this._res);

  TRes _res;

  call({Input$FileFilterType? filter}) => _res;
}

class Query$TasksCountFiles {
  Query$TasksCountFiles({required this.findFiles, this.$__typename = 'Query'});

  factory Query$TasksCountFiles.fromJson(Map<String, dynamic> json) {
    final l$findFiles = json['findFiles'];
    final l$$__typename = json['__typename'];
    return Query$TasksCountFiles(
      findFiles: Query$TasksCountFiles$findFiles.fromJson(
        (l$findFiles as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$TasksCountFiles$findFiles findFiles;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findFiles = findFiles;
    _resultData['findFiles'] = l$findFiles.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findFiles = findFiles;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findFiles, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$TasksCountFiles || runtimeType != other.runtimeType) {
      return false;
    }
    final l$findFiles = findFiles;
    final lOther$findFiles = other.findFiles;
    if (l$findFiles != lOther$findFiles) {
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

extension UtilityExtension$Query$TasksCountFiles on Query$TasksCountFiles {
  CopyWith$Query$TasksCountFiles<Query$TasksCountFiles> get copyWith =>
      CopyWith$Query$TasksCountFiles(this, (i) => i);
}

abstract class CopyWith$Query$TasksCountFiles<TRes> {
  factory CopyWith$Query$TasksCountFiles(
    Query$TasksCountFiles instance,
    TRes Function(Query$TasksCountFiles) then,
  ) = _CopyWithImpl$Query$TasksCountFiles;

  factory CopyWith$Query$TasksCountFiles.stub(TRes res) =
      _CopyWithStubImpl$Query$TasksCountFiles;

  TRes call({Query$TasksCountFiles$findFiles? findFiles, String? $__typename});
  CopyWith$Query$TasksCountFiles$findFiles<TRes> get findFiles;
}

class _CopyWithImpl$Query$TasksCountFiles<TRes>
    implements CopyWith$Query$TasksCountFiles<TRes> {
  _CopyWithImpl$Query$TasksCountFiles(this._instance, this._then);

  final Query$TasksCountFiles _instance;

  final TRes Function(Query$TasksCountFiles) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? findFiles = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$TasksCountFiles(
      findFiles: findFiles == _undefined || findFiles == null
          ? _instance.findFiles
          : (findFiles as Query$TasksCountFiles$findFiles),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$TasksCountFiles$findFiles<TRes> get findFiles {
    final local$findFiles = _instance.findFiles;
    return CopyWith$Query$TasksCountFiles$findFiles(
      local$findFiles,
      (e) => call(findFiles: e),
    );
  }
}

class _CopyWithStubImpl$Query$TasksCountFiles<TRes>
    implements CopyWith$Query$TasksCountFiles<TRes> {
  _CopyWithStubImpl$Query$TasksCountFiles(this._res);

  TRes _res;

  call({Query$TasksCountFiles$findFiles? findFiles, String? $__typename}) =>
      _res;

  CopyWith$Query$TasksCountFiles$findFiles<TRes> get findFiles =>
      CopyWith$Query$TasksCountFiles$findFiles.stub(_res);
}

const documentNodeQueryTasksCountFiles = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'TasksCountFiles'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'filter')),
          type: NamedTypeNode(
            name: NameNode(value: 'FileFilterType'),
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
            name: NameNode(value: 'findFiles'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'file_filter'),
                value: VariableNode(name: NameNode(value: 'filter')),
              ),
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: ObjectValueNode(
                  fields: [
                    ObjectFieldNode(
                      name: NameNode(value: 'per_page'),
                      value: IntValueNode(value: '0'),
                    ),
                  ],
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
Query$TasksCountFiles _parserFn$Query$TasksCountFiles(
  Map<String, dynamic> data,
) => Query$TasksCountFiles.fromJson(data);
typedef OnQueryComplete$Query$TasksCountFiles = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$TasksCountFiles?,
);

class Options$Query$TasksCountFiles
    extends graphql.QueryOptions<Query$TasksCountFiles> {
  Options$Query$TasksCountFiles({
    String? operationName,
    Variables$Query$TasksCountFiles? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$TasksCountFiles? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$TasksCountFiles? onComplete,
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
                 data == null ? null : _parserFn$Query$TasksCountFiles(data),
               ),
         onError: onError,
         document: documentNodeQueryTasksCountFiles,
         parserFn: _parserFn$Query$TasksCountFiles,
       );

  final OnQueryComplete$Query$TasksCountFiles? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$TasksCountFiles
    extends graphql.WatchQueryOptions<Query$TasksCountFiles> {
  WatchOptions$Query$TasksCountFiles({
    String? operationName,
    Variables$Query$TasksCountFiles? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$TasksCountFiles? typedOptimisticResult,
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
         document: documentNodeQueryTasksCountFiles,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$TasksCountFiles,
       );
}

class FetchMoreOptions$Query$TasksCountFiles extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$TasksCountFiles({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$TasksCountFiles? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryTasksCountFiles,
       );
}

extension ClientExtension$Query$TasksCountFiles on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$TasksCountFiles>> query$TasksCountFiles([
    Options$Query$TasksCountFiles? options,
  ]) async => await this.query(options ?? Options$Query$TasksCountFiles());

  graphql.ObservableQuery<Query$TasksCountFiles> watchQuery$TasksCountFiles([
    WatchOptions$Query$TasksCountFiles? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$TasksCountFiles());

  void writeQuery$TasksCountFiles({
    required Query$TasksCountFiles data,
    Variables$Query$TasksCountFiles? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryTasksCountFiles),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$TasksCountFiles? readQuery$TasksCountFiles({
    Variables$Query$TasksCountFiles? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryTasksCountFiles,
        ),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$TasksCountFiles.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$TasksCountFiles>
useQuery$TasksCountFiles([Options$Query$TasksCountFiles? options]) =>
    graphql_flutter.useQuery(options ?? Options$Query$TasksCountFiles());
graphql.ObservableQuery<Query$TasksCountFiles> useWatchQuery$TasksCountFiles([
  WatchOptions$Query$TasksCountFiles? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$TasksCountFiles(),
);

class Query$TasksCountFiles$Widget
    extends graphql_flutter.Query<Query$TasksCountFiles> {
  Query$TasksCountFiles$Widget({
    widgets.Key? key,
    Options$Query$TasksCountFiles? options,
    required graphql_flutter.QueryBuilder<Query$TasksCountFiles> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$TasksCountFiles(),
         builder: builder,
       );
}

class Query$TasksCountFiles$findFiles {
  Query$TasksCountFiles$findFiles({
    required this.count,
    this.$__typename = 'FindFilesResultType',
  });

  factory Query$TasksCountFiles$findFiles.fromJson(Map<String, dynamic> json) {
    final l$count = json['count'];
    final l$$__typename = json['__typename'];
    return Query$TasksCountFiles$findFiles(
      count: (l$count as int),
      $__typename: (l$$__typename as String),
    );
  }

  final int count;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$count = count;
    _resultData['count'] = l$count;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$count = count;
    final l$$__typename = $__typename;
    return Object.hashAll([l$count, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$TasksCountFiles$findFiles ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$count = count;
    final lOther$count = other.count;
    if (l$count != lOther$count) {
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

extension UtilityExtension$Query$TasksCountFiles$findFiles
    on Query$TasksCountFiles$findFiles {
  CopyWith$Query$TasksCountFiles$findFiles<Query$TasksCountFiles$findFiles>
  get copyWith => CopyWith$Query$TasksCountFiles$findFiles(this, (i) => i);
}

abstract class CopyWith$Query$TasksCountFiles$findFiles<TRes> {
  factory CopyWith$Query$TasksCountFiles$findFiles(
    Query$TasksCountFiles$findFiles instance,
    TRes Function(Query$TasksCountFiles$findFiles) then,
  ) = _CopyWithImpl$Query$TasksCountFiles$findFiles;

  factory CopyWith$Query$TasksCountFiles$findFiles.stub(TRes res) =
      _CopyWithStubImpl$Query$TasksCountFiles$findFiles;

  TRes call({int? count, String? $__typename});
}

class _CopyWithImpl$Query$TasksCountFiles$findFiles<TRes>
    implements CopyWith$Query$TasksCountFiles$findFiles<TRes> {
  _CopyWithImpl$Query$TasksCountFiles$findFiles(this._instance, this._then);

  final Query$TasksCountFiles$findFiles _instance;

  final TRes Function(Query$TasksCountFiles$findFiles) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? count = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$TasksCountFiles$findFiles(
          count: count == _undefined || count == null
              ? _instance.count
              : (count as int),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Query$TasksCountFiles$findFiles<TRes>
    implements CopyWith$Query$TasksCountFiles$findFiles<TRes> {
  _CopyWithStubImpl$Query$TasksCountFiles$findFiles(this._res);

  TRes _res;

  call({int? count, String? $__typename}) => _res;
}

class Variables$Query$TasksReachMedia {
  factory Variables$Query$TasksReachMedia({
    Input$SceneFilterType? scenes,
    Input$SceneFilterType? scenesInside,
    Input$ImageFilterType? images,
    Input$ImageFilterType? imagesInside,
    Input$GalleryFilterType? galleries,
    Input$GalleryFilterType? galleriesInside,
  }) => Variables$Query$TasksReachMedia._({
    if (scenes != null) r'scenes': scenes,
    if (scenesInside != null) r'scenesInside': scenesInside,
    if (images != null) r'images': images,
    if (imagesInside != null) r'imagesInside': imagesInside,
    if (galleries != null) r'galleries': galleries,
    if (galleriesInside != null) r'galleriesInside': galleriesInside,
  });

  Variables$Query$TasksReachMedia._(this._$data);

  factory Variables$Query$TasksReachMedia.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('scenes')) {
      final l$scenes = data['scenes'];
      result$data['scenes'] = l$scenes == null
          ? null
          : Input$SceneFilterType.fromJson((l$scenes as Map<String, dynamic>));
    }
    if (data.containsKey('scenesInside')) {
      final l$scenesInside = data['scenesInside'];
      result$data['scenesInside'] = l$scenesInside == null
          ? null
          : Input$SceneFilterType.fromJson(
              (l$scenesInside as Map<String, dynamic>),
            );
    }
    if (data.containsKey('images')) {
      final l$images = data['images'];
      result$data['images'] = l$images == null
          ? null
          : Input$ImageFilterType.fromJson((l$images as Map<String, dynamic>));
    }
    if (data.containsKey('imagesInside')) {
      final l$imagesInside = data['imagesInside'];
      result$data['imagesInside'] = l$imagesInside == null
          ? null
          : Input$ImageFilterType.fromJson(
              (l$imagesInside as Map<String, dynamic>),
            );
    }
    if (data.containsKey('galleries')) {
      final l$galleries = data['galleries'];
      result$data['galleries'] = l$galleries == null
          ? null
          : Input$GalleryFilterType.fromJson(
              (l$galleries as Map<String, dynamic>),
            );
    }
    if (data.containsKey('galleriesInside')) {
      final l$galleriesInside = data['galleriesInside'];
      result$data['galleriesInside'] = l$galleriesInside == null
          ? null
          : Input$GalleryFilterType.fromJson(
              (l$galleriesInside as Map<String, dynamic>),
            );
    }
    return Variables$Query$TasksReachMedia._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$SceneFilterType? get scenes =>
      (_$data['scenes'] as Input$SceneFilterType?);

  Input$SceneFilterType? get scenesInside =>
      (_$data['scenesInside'] as Input$SceneFilterType?);

  Input$ImageFilterType? get images =>
      (_$data['images'] as Input$ImageFilterType?);

  Input$ImageFilterType? get imagesInside =>
      (_$data['imagesInside'] as Input$ImageFilterType?);

  Input$GalleryFilterType? get galleries =>
      (_$data['galleries'] as Input$GalleryFilterType?);

  Input$GalleryFilterType? get galleriesInside =>
      (_$data['galleriesInside'] as Input$GalleryFilterType?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('scenes')) {
      final l$scenes = scenes;
      result$data['scenes'] = l$scenes?.toJson();
    }
    if (_$data.containsKey('scenesInside')) {
      final l$scenesInside = scenesInside;
      result$data['scenesInside'] = l$scenesInside?.toJson();
    }
    if (_$data.containsKey('images')) {
      final l$images = images;
      result$data['images'] = l$images?.toJson();
    }
    if (_$data.containsKey('imagesInside')) {
      final l$imagesInside = imagesInside;
      result$data['imagesInside'] = l$imagesInside?.toJson();
    }
    if (_$data.containsKey('galleries')) {
      final l$galleries = galleries;
      result$data['galleries'] = l$galleries?.toJson();
    }
    if (_$data.containsKey('galleriesInside')) {
      final l$galleriesInside = galleriesInside;
      result$data['galleriesInside'] = l$galleriesInside?.toJson();
    }
    return result$data;
  }

  CopyWith$Variables$Query$TasksReachMedia<Variables$Query$TasksReachMedia>
  get copyWith => CopyWith$Variables$Query$TasksReachMedia(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$TasksReachMedia ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$scenes = scenes;
    final lOther$scenes = other.scenes;
    if (_$data.containsKey('scenes') != other._$data.containsKey('scenes')) {
      return false;
    }
    if (l$scenes != lOther$scenes) {
      return false;
    }
    final l$scenesInside = scenesInside;
    final lOther$scenesInside = other.scenesInside;
    if (_$data.containsKey('scenesInside') !=
        other._$data.containsKey('scenesInside')) {
      return false;
    }
    if (l$scenesInside != lOther$scenesInside) {
      return false;
    }
    final l$images = images;
    final lOther$images = other.images;
    if (_$data.containsKey('images') != other._$data.containsKey('images')) {
      return false;
    }
    if (l$images != lOther$images) {
      return false;
    }
    final l$imagesInside = imagesInside;
    final lOther$imagesInside = other.imagesInside;
    if (_$data.containsKey('imagesInside') !=
        other._$data.containsKey('imagesInside')) {
      return false;
    }
    if (l$imagesInside != lOther$imagesInside) {
      return false;
    }
    final l$galleries = galleries;
    final lOther$galleries = other.galleries;
    if (_$data.containsKey('galleries') !=
        other._$data.containsKey('galleries')) {
      return false;
    }
    if (l$galleries != lOther$galleries) {
      return false;
    }
    final l$galleriesInside = galleriesInside;
    final lOther$galleriesInside = other.galleriesInside;
    if (_$data.containsKey('galleriesInside') !=
        other._$data.containsKey('galleriesInside')) {
      return false;
    }
    if (l$galleriesInside != lOther$galleriesInside) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$scenes = scenes;
    final l$scenesInside = scenesInside;
    final l$images = images;
    final l$imagesInside = imagesInside;
    final l$galleries = galleries;
    final l$galleriesInside = galleriesInside;
    return Object.hashAll([
      _$data.containsKey('scenes') ? l$scenes : const {},
      _$data.containsKey('scenesInside') ? l$scenesInside : const {},
      _$data.containsKey('images') ? l$images : const {},
      _$data.containsKey('imagesInside') ? l$imagesInside : const {},
      _$data.containsKey('galleries') ? l$galleries : const {},
      _$data.containsKey('galleriesInside') ? l$galleriesInside : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$TasksReachMedia<TRes> {
  factory CopyWith$Variables$Query$TasksReachMedia(
    Variables$Query$TasksReachMedia instance,
    TRes Function(Variables$Query$TasksReachMedia) then,
  ) = _CopyWithImpl$Variables$Query$TasksReachMedia;

  factory CopyWith$Variables$Query$TasksReachMedia.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$TasksReachMedia;

  TRes call({
    Input$SceneFilterType? scenes,
    Input$SceneFilterType? scenesInside,
    Input$ImageFilterType? images,
    Input$ImageFilterType? imagesInside,
    Input$GalleryFilterType? galleries,
    Input$GalleryFilterType? galleriesInside,
  });
}

class _CopyWithImpl$Variables$Query$TasksReachMedia<TRes>
    implements CopyWith$Variables$Query$TasksReachMedia<TRes> {
  _CopyWithImpl$Variables$Query$TasksReachMedia(this._instance, this._then);

  final Variables$Query$TasksReachMedia _instance;

  final TRes Function(Variables$Query$TasksReachMedia) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? scenes = _undefined,
    Object? scenesInside = _undefined,
    Object? images = _undefined,
    Object? imagesInside = _undefined,
    Object? galleries = _undefined,
    Object? galleriesInside = _undefined,
  }) => _then(
    Variables$Query$TasksReachMedia._({
      ..._instance._$data,
      if (scenes != _undefined) 'scenes': (scenes as Input$SceneFilterType?),
      if (scenesInside != _undefined)
        'scenesInside': (scenesInside as Input$SceneFilterType?),
      if (images != _undefined) 'images': (images as Input$ImageFilterType?),
      if (imagesInside != _undefined)
        'imagesInside': (imagesInside as Input$ImageFilterType?),
      if (galleries != _undefined)
        'galleries': (galleries as Input$GalleryFilterType?),
      if (galleriesInside != _undefined)
        'galleriesInside': (galleriesInside as Input$GalleryFilterType?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$TasksReachMedia<TRes>
    implements CopyWith$Variables$Query$TasksReachMedia<TRes> {
  _CopyWithStubImpl$Variables$Query$TasksReachMedia(this._res);

  TRes _res;

  call({
    Input$SceneFilterType? scenes,
    Input$SceneFilterType? scenesInside,
    Input$ImageFilterType? images,
    Input$ImageFilterType? imagesInside,
    Input$GalleryFilterType? galleries,
    Input$GalleryFilterType? galleriesInside,
  }) => _res;
}

class Query$TasksReachMedia {
  Query$TasksReachMedia({
    required this.scenes,
    required this.scenesInside,
    required this.images,
    required this.imagesInside,
    required this.galleries,
    required this.galleriesInside,
    this.$__typename = 'Query',
  });

  factory Query$TasksReachMedia.fromJson(Map<String, dynamic> json) {
    final l$scenes = json['scenes'];
    final l$scenesInside = json['scenesInside'];
    final l$images = json['images'];
    final l$imagesInside = json['imagesInside'];
    final l$galleries = json['galleries'];
    final l$galleriesInside = json['galleriesInside'];
    final l$$__typename = json['__typename'];
    return Query$TasksReachMedia(
      scenes: Query$TasksReachMedia$scenes.fromJson(
        (l$scenes as Map<String, dynamic>),
      ),
      scenesInside: Query$TasksReachMedia$scenesInside.fromJson(
        (l$scenesInside as Map<String, dynamic>),
      ),
      images: Query$TasksReachMedia$images.fromJson(
        (l$images as Map<String, dynamic>),
      ),
      imagesInside: Query$TasksReachMedia$imagesInside.fromJson(
        (l$imagesInside as Map<String, dynamic>),
      ),
      galleries: Query$TasksReachMedia$galleries.fromJson(
        (l$galleries as Map<String, dynamic>),
      ),
      galleriesInside: Query$TasksReachMedia$galleriesInside.fromJson(
        (l$galleriesInside as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$TasksReachMedia$scenes scenes;

  final Query$TasksReachMedia$scenesInside scenesInside;

  final Query$TasksReachMedia$images images;

  final Query$TasksReachMedia$imagesInside imagesInside;

  final Query$TasksReachMedia$galleries galleries;

  final Query$TasksReachMedia$galleriesInside galleriesInside;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$scenes = scenes;
    _resultData['scenes'] = l$scenes.toJson();
    final l$scenesInside = scenesInside;
    _resultData['scenesInside'] = l$scenesInside.toJson();
    final l$images = images;
    _resultData['images'] = l$images.toJson();
    final l$imagesInside = imagesInside;
    _resultData['imagesInside'] = l$imagesInside.toJson();
    final l$galleries = galleries;
    _resultData['galleries'] = l$galleries.toJson();
    final l$galleriesInside = galleriesInside;
    _resultData['galleriesInside'] = l$galleriesInside.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$scenes = scenes;
    final l$scenesInside = scenesInside;
    final l$images = images;
    final l$imagesInside = imagesInside;
    final l$galleries = galleries;
    final l$galleriesInside = galleriesInside;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$scenes,
      l$scenesInside,
      l$images,
      l$imagesInside,
      l$galleries,
      l$galleriesInside,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$TasksReachMedia || runtimeType != other.runtimeType) {
      return false;
    }
    final l$scenes = scenes;
    final lOther$scenes = other.scenes;
    if (l$scenes != lOther$scenes) {
      return false;
    }
    final l$scenesInside = scenesInside;
    final lOther$scenesInside = other.scenesInside;
    if (l$scenesInside != lOther$scenesInside) {
      return false;
    }
    final l$images = images;
    final lOther$images = other.images;
    if (l$images != lOther$images) {
      return false;
    }
    final l$imagesInside = imagesInside;
    final lOther$imagesInside = other.imagesInside;
    if (l$imagesInside != lOther$imagesInside) {
      return false;
    }
    final l$galleries = galleries;
    final lOther$galleries = other.galleries;
    if (l$galleries != lOther$galleries) {
      return false;
    }
    final l$galleriesInside = galleriesInside;
    final lOther$galleriesInside = other.galleriesInside;
    if (l$galleriesInside != lOther$galleriesInside) {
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

extension UtilityExtension$Query$TasksReachMedia on Query$TasksReachMedia {
  CopyWith$Query$TasksReachMedia<Query$TasksReachMedia> get copyWith =>
      CopyWith$Query$TasksReachMedia(this, (i) => i);
}

abstract class CopyWith$Query$TasksReachMedia<TRes> {
  factory CopyWith$Query$TasksReachMedia(
    Query$TasksReachMedia instance,
    TRes Function(Query$TasksReachMedia) then,
  ) = _CopyWithImpl$Query$TasksReachMedia;

  factory CopyWith$Query$TasksReachMedia.stub(TRes res) =
      _CopyWithStubImpl$Query$TasksReachMedia;

  TRes call({
    Query$TasksReachMedia$scenes? scenes,
    Query$TasksReachMedia$scenesInside? scenesInside,
    Query$TasksReachMedia$images? images,
    Query$TasksReachMedia$imagesInside? imagesInside,
    Query$TasksReachMedia$galleries? galleries,
    Query$TasksReachMedia$galleriesInside? galleriesInside,
    String? $__typename,
  });
  CopyWith$Query$TasksReachMedia$scenes<TRes> get scenes;
  CopyWith$Query$TasksReachMedia$scenesInside<TRes> get scenesInside;
  CopyWith$Query$TasksReachMedia$images<TRes> get images;
  CopyWith$Query$TasksReachMedia$imagesInside<TRes> get imagesInside;
  CopyWith$Query$TasksReachMedia$galleries<TRes> get galleries;
  CopyWith$Query$TasksReachMedia$galleriesInside<TRes> get galleriesInside;
}

class _CopyWithImpl$Query$TasksReachMedia<TRes>
    implements CopyWith$Query$TasksReachMedia<TRes> {
  _CopyWithImpl$Query$TasksReachMedia(this._instance, this._then);

  final Query$TasksReachMedia _instance;

  final TRes Function(Query$TasksReachMedia) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? scenes = _undefined,
    Object? scenesInside = _undefined,
    Object? images = _undefined,
    Object? imagesInside = _undefined,
    Object? galleries = _undefined,
    Object? galleriesInside = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$TasksReachMedia(
      scenes: scenes == _undefined || scenes == null
          ? _instance.scenes
          : (scenes as Query$TasksReachMedia$scenes),
      scenesInside: scenesInside == _undefined || scenesInside == null
          ? _instance.scenesInside
          : (scenesInside as Query$TasksReachMedia$scenesInside),
      images: images == _undefined || images == null
          ? _instance.images
          : (images as Query$TasksReachMedia$images),
      imagesInside: imagesInside == _undefined || imagesInside == null
          ? _instance.imagesInside
          : (imagesInside as Query$TasksReachMedia$imagesInside),
      galleries: galleries == _undefined || galleries == null
          ? _instance.galleries
          : (galleries as Query$TasksReachMedia$galleries),
      galleriesInside: galleriesInside == _undefined || galleriesInside == null
          ? _instance.galleriesInside
          : (galleriesInside as Query$TasksReachMedia$galleriesInside),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$TasksReachMedia$scenes<TRes> get scenes {
    final local$scenes = _instance.scenes;
    return CopyWith$Query$TasksReachMedia$scenes(
      local$scenes,
      (e) => call(scenes: e),
    );
  }

  CopyWith$Query$TasksReachMedia$scenesInside<TRes> get scenesInside {
    final local$scenesInside = _instance.scenesInside;
    return CopyWith$Query$TasksReachMedia$scenesInside(
      local$scenesInside,
      (e) => call(scenesInside: e),
    );
  }

  CopyWith$Query$TasksReachMedia$images<TRes> get images {
    final local$images = _instance.images;
    return CopyWith$Query$TasksReachMedia$images(
      local$images,
      (e) => call(images: e),
    );
  }

  CopyWith$Query$TasksReachMedia$imagesInside<TRes> get imagesInside {
    final local$imagesInside = _instance.imagesInside;
    return CopyWith$Query$TasksReachMedia$imagesInside(
      local$imagesInside,
      (e) => call(imagesInside: e),
    );
  }

  CopyWith$Query$TasksReachMedia$galleries<TRes> get galleries {
    final local$galleries = _instance.galleries;
    return CopyWith$Query$TasksReachMedia$galleries(
      local$galleries,
      (e) => call(galleries: e),
    );
  }

  CopyWith$Query$TasksReachMedia$galleriesInside<TRes> get galleriesInside {
    final local$galleriesInside = _instance.galleriesInside;
    return CopyWith$Query$TasksReachMedia$galleriesInside(
      local$galleriesInside,
      (e) => call(galleriesInside: e),
    );
  }
}

class _CopyWithStubImpl$Query$TasksReachMedia<TRes>
    implements CopyWith$Query$TasksReachMedia<TRes> {
  _CopyWithStubImpl$Query$TasksReachMedia(this._res);

  TRes _res;

  call({
    Query$TasksReachMedia$scenes? scenes,
    Query$TasksReachMedia$scenesInside? scenesInside,
    Query$TasksReachMedia$images? images,
    Query$TasksReachMedia$imagesInside? imagesInside,
    Query$TasksReachMedia$galleries? galleries,
    Query$TasksReachMedia$galleriesInside? galleriesInside,
    String? $__typename,
  }) => _res;

  CopyWith$Query$TasksReachMedia$scenes<TRes> get scenes =>
      CopyWith$Query$TasksReachMedia$scenes.stub(_res);

  CopyWith$Query$TasksReachMedia$scenesInside<TRes> get scenesInside =>
      CopyWith$Query$TasksReachMedia$scenesInside.stub(_res);

  CopyWith$Query$TasksReachMedia$images<TRes> get images =>
      CopyWith$Query$TasksReachMedia$images.stub(_res);

  CopyWith$Query$TasksReachMedia$imagesInside<TRes> get imagesInside =>
      CopyWith$Query$TasksReachMedia$imagesInside.stub(_res);

  CopyWith$Query$TasksReachMedia$galleries<TRes> get galleries =>
      CopyWith$Query$TasksReachMedia$galleries.stub(_res);

  CopyWith$Query$TasksReachMedia$galleriesInside<TRes> get galleriesInside =>
      CopyWith$Query$TasksReachMedia$galleriesInside.stub(_res);
}

const documentNodeQueryTasksReachMedia = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'TasksReachMedia'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'scenes')),
          type: NamedTypeNode(
            name: NameNode(value: 'SceneFilterType'),
            isNonNull: false,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'scenesInside')),
          type: NamedTypeNode(
            name: NameNode(value: 'SceneFilterType'),
            isNonNull: false,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'images')),
          type: NamedTypeNode(
            name: NameNode(value: 'ImageFilterType'),
            isNonNull: false,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'imagesInside')),
          type: NamedTypeNode(
            name: NameNode(value: 'ImageFilterType'),
            isNonNull: false,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'galleries')),
          type: NamedTypeNode(
            name: NameNode(value: 'GalleryFilterType'),
            isNonNull: false,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'galleriesInside')),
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
            name: NameNode(value: 'findScenes'),
            alias: NameNode(value: 'scenes'),
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'scene_filter'),
                value: VariableNode(name: NameNode(value: 'scenes')),
              ),
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: ObjectValueNode(
                  fields: [
                    ObjectFieldNode(
                      name: NameNode(value: 'per_page'),
                      value: IntValueNode(value: '0'),
                    ),
                  ],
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
            name: NameNode(value: 'findScenes'),
            alias: NameNode(value: 'scenesInside'),
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'scene_filter'),
                value: VariableNode(name: NameNode(value: 'scenesInside')),
              ),
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: ObjectValueNode(
                  fields: [
                    ObjectFieldNode(
                      name: NameNode(value: 'per_page'),
                      value: IntValueNode(value: '0'),
                    ),
                  ],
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
            name: NameNode(value: 'findImages'),
            alias: NameNode(value: 'images'),
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'image_filter'),
                value: VariableNode(name: NameNode(value: 'images')),
              ),
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: ObjectValueNode(
                  fields: [
                    ObjectFieldNode(
                      name: NameNode(value: 'per_page'),
                      value: IntValueNode(value: '0'),
                    ),
                  ],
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
            name: NameNode(value: 'findImages'),
            alias: NameNode(value: 'imagesInside'),
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'image_filter'),
                value: VariableNode(name: NameNode(value: 'imagesInside')),
              ),
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: ObjectValueNode(
                  fields: [
                    ObjectFieldNode(
                      name: NameNode(value: 'per_page'),
                      value: IntValueNode(value: '0'),
                    ),
                  ],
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
            alias: NameNode(value: 'galleries'),
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'gallery_filter'),
                value: VariableNode(name: NameNode(value: 'galleries')),
              ),
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: ObjectValueNode(
                  fields: [
                    ObjectFieldNode(
                      name: NameNode(value: 'per_page'),
                      value: IntValueNode(value: '0'),
                    ),
                  ],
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
            alias: NameNode(value: 'galleriesInside'),
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'gallery_filter'),
                value: VariableNode(name: NameNode(value: 'galleriesInside')),
              ),
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: ObjectValueNode(
                  fields: [
                    ObjectFieldNode(
                      name: NameNode(value: 'per_page'),
                      value: IntValueNode(value: '0'),
                    ),
                  ],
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
Query$TasksReachMedia _parserFn$Query$TasksReachMedia(
  Map<String, dynamic> data,
) => Query$TasksReachMedia.fromJson(data);
typedef OnQueryComplete$Query$TasksReachMedia = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$TasksReachMedia?,
);

class Options$Query$TasksReachMedia
    extends graphql.QueryOptions<Query$TasksReachMedia> {
  Options$Query$TasksReachMedia({
    String? operationName,
    Variables$Query$TasksReachMedia? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$TasksReachMedia? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$TasksReachMedia? onComplete,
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
                 data == null ? null : _parserFn$Query$TasksReachMedia(data),
               ),
         onError: onError,
         document: documentNodeQueryTasksReachMedia,
         parserFn: _parserFn$Query$TasksReachMedia,
       );

  final OnQueryComplete$Query$TasksReachMedia? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$TasksReachMedia
    extends graphql.WatchQueryOptions<Query$TasksReachMedia> {
  WatchOptions$Query$TasksReachMedia({
    String? operationName,
    Variables$Query$TasksReachMedia? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$TasksReachMedia? typedOptimisticResult,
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
         document: documentNodeQueryTasksReachMedia,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$TasksReachMedia,
       );
}

class FetchMoreOptions$Query$TasksReachMedia extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$TasksReachMedia({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$TasksReachMedia? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryTasksReachMedia,
       );
}

extension ClientExtension$Query$TasksReachMedia on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$TasksReachMedia>> query$TasksReachMedia([
    Options$Query$TasksReachMedia? options,
  ]) async => await this.query(options ?? Options$Query$TasksReachMedia());

  graphql.ObservableQuery<Query$TasksReachMedia> watchQuery$TasksReachMedia([
    WatchOptions$Query$TasksReachMedia? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$TasksReachMedia());

  void writeQuery$TasksReachMedia({
    required Query$TasksReachMedia data,
    Variables$Query$TasksReachMedia? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryTasksReachMedia),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$TasksReachMedia? readQuery$TasksReachMedia({
    Variables$Query$TasksReachMedia? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryTasksReachMedia,
        ),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$TasksReachMedia.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$TasksReachMedia>
useQuery$TasksReachMedia([Options$Query$TasksReachMedia? options]) =>
    graphql_flutter.useQuery(options ?? Options$Query$TasksReachMedia());
graphql.ObservableQuery<Query$TasksReachMedia> useWatchQuery$TasksReachMedia([
  WatchOptions$Query$TasksReachMedia? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$TasksReachMedia(),
);

class Query$TasksReachMedia$Widget
    extends graphql_flutter.Query<Query$TasksReachMedia> {
  Query$TasksReachMedia$Widget({
    widgets.Key? key,
    Options$Query$TasksReachMedia? options,
    required graphql_flutter.QueryBuilder<Query$TasksReachMedia> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$TasksReachMedia(),
         builder: builder,
       );
}

class Query$TasksReachMedia$scenes {
  Query$TasksReachMedia$scenes({
    required this.count,
    this.$__typename = 'FindScenesResultType',
  });

  factory Query$TasksReachMedia$scenes.fromJson(Map<String, dynamic> json) {
    final l$count = json['count'];
    final l$$__typename = json['__typename'];
    return Query$TasksReachMedia$scenes(
      count: (l$count as int),
      $__typename: (l$$__typename as String),
    );
  }

  final int count;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$count = count;
    _resultData['count'] = l$count;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$count = count;
    final l$$__typename = $__typename;
    return Object.hashAll([l$count, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$TasksReachMedia$scenes ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$count = count;
    final lOther$count = other.count;
    if (l$count != lOther$count) {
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

extension UtilityExtension$Query$TasksReachMedia$scenes
    on Query$TasksReachMedia$scenes {
  CopyWith$Query$TasksReachMedia$scenes<Query$TasksReachMedia$scenes>
  get copyWith => CopyWith$Query$TasksReachMedia$scenes(this, (i) => i);
}

abstract class CopyWith$Query$TasksReachMedia$scenes<TRes> {
  factory CopyWith$Query$TasksReachMedia$scenes(
    Query$TasksReachMedia$scenes instance,
    TRes Function(Query$TasksReachMedia$scenes) then,
  ) = _CopyWithImpl$Query$TasksReachMedia$scenes;

  factory CopyWith$Query$TasksReachMedia$scenes.stub(TRes res) =
      _CopyWithStubImpl$Query$TasksReachMedia$scenes;

  TRes call({int? count, String? $__typename});
}

class _CopyWithImpl$Query$TasksReachMedia$scenes<TRes>
    implements CopyWith$Query$TasksReachMedia$scenes<TRes> {
  _CopyWithImpl$Query$TasksReachMedia$scenes(this._instance, this._then);

  final Query$TasksReachMedia$scenes _instance;

  final TRes Function(Query$TasksReachMedia$scenes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? count = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$TasksReachMedia$scenes(
          count: count == _undefined || count == null
              ? _instance.count
              : (count as int),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Query$TasksReachMedia$scenes<TRes>
    implements CopyWith$Query$TasksReachMedia$scenes<TRes> {
  _CopyWithStubImpl$Query$TasksReachMedia$scenes(this._res);

  TRes _res;

  call({int? count, String? $__typename}) => _res;
}

class Query$TasksReachMedia$scenesInside {
  Query$TasksReachMedia$scenesInside({
    required this.count,
    this.$__typename = 'FindScenesResultType',
  });

  factory Query$TasksReachMedia$scenesInside.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$count = json['count'];
    final l$$__typename = json['__typename'];
    return Query$TasksReachMedia$scenesInside(
      count: (l$count as int),
      $__typename: (l$$__typename as String),
    );
  }

  final int count;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$count = count;
    _resultData['count'] = l$count;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$count = count;
    final l$$__typename = $__typename;
    return Object.hashAll([l$count, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$TasksReachMedia$scenesInside ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$count = count;
    final lOther$count = other.count;
    if (l$count != lOther$count) {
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

extension UtilityExtension$Query$TasksReachMedia$scenesInside
    on Query$TasksReachMedia$scenesInside {
  CopyWith$Query$TasksReachMedia$scenesInside<
    Query$TasksReachMedia$scenesInside
  >
  get copyWith => CopyWith$Query$TasksReachMedia$scenesInside(this, (i) => i);
}

abstract class CopyWith$Query$TasksReachMedia$scenesInside<TRes> {
  factory CopyWith$Query$TasksReachMedia$scenesInside(
    Query$TasksReachMedia$scenesInside instance,
    TRes Function(Query$TasksReachMedia$scenesInside) then,
  ) = _CopyWithImpl$Query$TasksReachMedia$scenesInside;

  factory CopyWith$Query$TasksReachMedia$scenesInside.stub(TRes res) =
      _CopyWithStubImpl$Query$TasksReachMedia$scenesInside;

  TRes call({int? count, String? $__typename});
}

class _CopyWithImpl$Query$TasksReachMedia$scenesInside<TRes>
    implements CopyWith$Query$TasksReachMedia$scenesInside<TRes> {
  _CopyWithImpl$Query$TasksReachMedia$scenesInside(this._instance, this._then);

  final Query$TasksReachMedia$scenesInside _instance;

  final TRes Function(Query$TasksReachMedia$scenesInside) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? count = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$TasksReachMedia$scenesInside(
          count: count == _undefined || count == null
              ? _instance.count
              : (count as int),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Query$TasksReachMedia$scenesInside<TRes>
    implements CopyWith$Query$TasksReachMedia$scenesInside<TRes> {
  _CopyWithStubImpl$Query$TasksReachMedia$scenesInside(this._res);

  TRes _res;

  call({int? count, String? $__typename}) => _res;
}

class Query$TasksReachMedia$images {
  Query$TasksReachMedia$images({
    required this.count,
    this.$__typename = 'FindImagesResultType',
  });

  factory Query$TasksReachMedia$images.fromJson(Map<String, dynamic> json) {
    final l$count = json['count'];
    final l$$__typename = json['__typename'];
    return Query$TasksReachMedia$images(
      count: (l$count as int),
      $__typename: (l$$__typename as String),
    );
  }

  final int count;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$count = count;
    _resultData['count'] = l$count;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$count = count;
    final l$$__typename = $__typename;
    return Object.hashAll([l$count, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$TasksReachMedia$images ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$count = count;
    final lOther$count = other.count;
    if (l$count != lOther$count) {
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

extension UtilityExtension$Query$TasksReachMedia$images
    on Query$TasksReachMedia$images {
  CopyWith$Query$TasksReachMedia$images<Query$TasksReachMedia$images>
  get copyWith => CopyWith$Query$TasksReachMedia$images(this, (i) => i);
}

abstract class CopyWith$Query$TasksReachMedia$images<TRes> {
  factory CopyWith$Query$TasksReachMedia$images(
    Query$TasksReachMedia$images instance,
    TRes Function(Query$TasksReachMedia$images) then,
  ) = _CopyWithImpl$Query$TasksReachMedia$images;

  factory CopyWith$Query$TasksReachMedia$images.stub(TRes res) =
      _CopyWithStubImpl$Query$TasksReachMedia$images;

  TRes call({int? count, String? $__typename});
}

class _CopyWithImpl$Query$TasksReachMedia$images<TRes>
    implements CopyWith$Query$TasksReachMedia$images<TRes> {
  _CopyWithImpl$Query$TasksReachMedia$images(this._instance, this._then);

  final Query$TasksReachMedia$images _instance;

  final TRes Function(Query$TasksReachMedia$images) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? count = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$TasksReachMedia$images(
          count: count == _undefined || count == null
              ? _instance.count
              : (count as int),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Query$TasksReachMedia$images<TRes>
    implements CopyWith$Query$TasksReachMedia$images<TRes> {
  _CopyWithStubImpl$Query$TasksReachMedia$images(this._res);

  TRes _res;

  call({int? count, String? $__typename}) => _res;
}

class Query$TasksReachMedia$imagesInside {
  Query$TasksReachMedia$imagesInside({
    required this.count,
    this.$__typename = 'FindImagesResultType',
  });

  factory Query$TasksReachMedia$imagesInside.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$count = json['count'];
    final l$$__typename = json['__typename'];
    return Query$TasksReachMedia$imagesInside(
      count: (l$count as int),
      $__typename: (l$$__typename as String),
    );
  }

  final int count;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$count = count;
    _resultData['count'] = l$count;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$count = count;
    final l$$__typename = $__typename;
    return Object.hashAll([l$count, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$TasksReachMedia$imagesInside ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$count = count;
    final lOther$count = other.count;
    if (l$count != lOther$count) {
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

extension UtilityExtension$Query$TasksReachMedia$imagesInside
    on Query$TasksReachMedia$imagesInside {
  CopyWith$Query$TasksReachMedia$imagesInside<
    Query$TasksReachMedia$imagesInside
  >
  get copyWith => CopyWith$Query$TasksReachMedia$imagesInside(this, (i) => i);
}

abstract class CopyWith$Query$TasksReachMedia$imagesInside<TRes> {
  factory CopyWith$Query$TasksReachMedia$imagesInside(
    Query$TasksReachMedia$imagesInside instance,
    TRes Function(Query$TasksReachMedia$imagesInside) then,
  ) = _CopyWithImpl$Query$TasksReachMedia$imagesInside;

  factory CopyWith$Query$TasksReachMedia$imagesInside.stub(TRes res) =
      _CopyWithStubImpl$Query$TasksReachMedia$imagesInside;

  TRes call({int? count, String? $__typename});
}

class _CopyWithImpl$Query$TasksReachMedia$imagesInside<TRes>
    implements CopyWith$Query$TasksReachMedia$imagesInside<TRes> {
  _CopyWithImpl$Query$TasksReachMedia$imagesInside(this._instance, this._then);

  final Query$TasksReachMedia$imagesInside _instance;

  final TRes Function(Query$TasksReachMedia$imagesInside) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? count = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$TasksReachMedia$imagesInside(
          count: count == _undefined || count == null
              ? _instance.count
              : (count as int),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Query$TasksReachMedia$imagesInside<TRes>
    implements CopyWith$Query$TasksReachMedia$imagesInside<TRes> {
  _CopyWithStubImpl$Query$TasksReachMedia$imagesInside(this._res);

  TRes _res;

  call({int? count, String? $__typename}) => _res;
}

class Query$TasksReachMedia$galleries {
  Query$TasksReachMedia$galleries({
    required this.count,
    this.$__typename = 'FindGalleriesResultType',
  });

  factory Query$TasksReachMedia$galleries.fromJson(Map<String, dynamic> json) {
    final l$count = json['count'];
    final l$$__typename = json['__typename'];
    return Query$TasksReachMedia$galleries(
      count: (l$count as int),
      $__typename: (l$$__typename as String),
    );
  }

  final int count;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$count = count;
    _resultData['count'] = l$count;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$count = count;
    final l$$__typename = $__typename;
    return Object.hashAll([l$count, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$TasksReachMedia$galleries ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$count = count;
    final lOther$count = other.count;
    if (l$count != lOther$count) {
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

extension UtilityExtension$Query$TasksReachMedia$galleries
    on Query$TasksReachMedia$galleries {
  CopyWith$Query$TasksReachMedia$galleries<Query$TasksReachMedia$galleries>
  get copyWith => CopyWith$Query$TasksReachMedia$galleries(this, (i) => i);
}

abstract class CopyWith$Query$TasksReachMedia$galleries<TRes> {
  factory CopyWith$Query$TasksReachMedia$galleries(
    Query$TasksReachMedia$galleries instance,
    TRes Function(Query$TasksReachMedia$galleries) then,
  ) = _CopyWithImpl$Query$TasksReachMedia$galleries;

  factory CopyWith$Query$TasksReachMedia$galleries.stub(TRes res) =
      _CopyWithStubImpl$Query$TasksReachMedia$galleries;

  TRes call({int? count, String? $__typename});
}

class _CopyWithImpl$Query$TasksReachMedia$galleries<TRes>
    implements CopyWith$Query$TasksReachMedia$galleries<TRes> {
  _CopyWithImpl$Query$TasksReachMedia$galleries(this._instance, this._then);

  final Query$TasksReachMedia$galleries _instance;

  final TRes Function(Query$TasksReachMedia$galleries) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? count = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$TasksReachMedia$galleries(
          count: count == _undefined || count == null
              ? _instance.count
              : (count as int),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Query$TasksReachMedia$galleries<TRes>
    implements CopyWith$Query$TasksReachMedia$galleries<TRes> {
  _CopyWithStubImpl$Query$TasksReachMedia$galleries(this._res);

  TRes _res;

  call({int? count, String? $__typename}) => _res;
}

class Query$TasksReachMedia$galleriesInside {
  Query$TasksReachMedia$galleriesInside({
    required this.count,
    this.$__typename = 'FindGalleriesResultType',
  });

  factory Query$TasksReachMedia$galleriesInside.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$count = json['count'];
    final l$$__typename = json['__typename'];
    return Query$TasksReachMedia$galleriesInside(
      count: (l$count as int),
      $__typename: (l$$__typename as String),
    );
  }

  final int count;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$count = count;
    _resultData['count'] = l$count;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$count = count;
    final l$$__typename = $__typename;
    return Object.hashAll([l$count, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$TasksReachMedia$galleriesInside ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$count = count;
    final lOther$count = other.count;
    if (l$count != lOther$count) {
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

extension UtilityExtension$Query$TasksReachMedia$galleriesInside
    on Query$TasksReachMedia$galleriesInside {
  CopyWith$Query$TasksReachMedia$galleriesInside<
    Query$TasksReachMedia$galleriesInside
  >
  get copyWith =>
      CopyWith$Query$TasksReachMedia$galleriesInside(this, (i) => i);
}

abstract class CopyWith$Query$TasksReachMedia$galleriesInside<TRes> {
  factory CopyWith$Query$TasksReachMedia$galleriesInside(
    Query$TasksReachMedia$galleriesInside instance,
    TRes Function(Query$TasksReachMedia$galleriesInside) then,
  ) = _CopyWithImpl$Query$TasksReachMedia$galleriesInside;

  factory CopyWith$Query$TasksReachMedia$galleriesInside.stub(TRes res) =
      _CopyWithStubImpl$Query$TasksReachMedia$galleriesInside;

  TRes call({int? count, String? $__typename});
}

class _CopyWithImpl$Query$TasksReachMedia$galleriesInside<TRes>
    implements CopyWith$Query$TasksReachMedia$galleriesInside<TRes> {
  _CopyWithImpl$Query$TasksReachMedia$galleriesInside(
    this._instance,
    this._then,
  );

  final Query$TasksReachMedia$galleriesInside _instance;

  final TRes Function(Query$TasksReachMedia$galleriesInside) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? count = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$TasksReachMedia$galleriesInside(
          count: count == _undefined || count == null
              ? _instance.count
              : (count as int),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Query$TasksReachMedia$galleriesInside<TRes>
    implements CopyWith$Query$TasksReachMedia$galleriesInside<TRes> {
  _CopyWithStubImpl$Query$TasksReachMedia$galleriesInside(this._res);

  TRes _res;

  call({int? count, String? $__typename}) => _res;
}

class Variables$Query$TasksReachFiles {
  factory Variables$Query$TasksReachFiles({
    Input$FileFilterType? exact,
    Input$FileFilterType? reached,
    Input$FileFilterType? like,
  }) => Variables$Query$TasksReachFiles._({
    if (exact != null) r'exact': exact,
    if (reached != null) r'reached': reached,
    if (like != null) r'like': like,
  });

  Variables$Query$TasksReachFiles._(this._$data);

  factory Variables$Query$TasksReachFiles.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('exact')) {
      final l$exact = data['exact'];
      result$data['exact'] = l$exact == null
          ? null
          : Input$FileFilterType.fromJson((l$exact as Map<String, dynamic>));
    }
    if (data.containsKey('reached')) {
      final l$reached = data['reached'];
      result$data['reached'] = l$reached == null
          ? null
          : Input$FileFilterType.fromJson((l$reached as Map<String, dynamic>));
    }
    if (data.containsKey('like')) {
      final l$like = data['like'];
      result$data['like'] = l$like == null
          ? null
          : Input$FileFilterType.fromJson((l$like as Map<String, dynamic>));
    }
    return Variables$Query$TasksReachFiles._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$FileFilterType? get exact => (_$data['exact'] as Input$FileFilterType?);

  Input$FileFilterType? get reached =>
      (_$data['reached'] as Input$FileFilterType?);

  Input$FileFilterType? get like => (_$data['like'] as Input$FileFilterType?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('exact')) {
      final l$exact = exact;
      result$data['exact'] = l$exact?.toJson();
    }
    if (_$data.containsKey('reached')) {
      final l$reached = reached;
      result$data['reached'] = l$reached?.toJson();
    }
    if (_$data.containsKey('like')) {
      final l$like = like;
      result$data['like'] = l$like?.toJson();
    }
    return result$data;
  }

  CopyWith$Variables$Query$TasksReachFiles<Variables$Query$TasksReachFiles>
  get copyWith => CopyWith$Variables$Query$TasksReachFiles(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$TasksReachFiles ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$exact = exact;
    final lOther$exact = other.exact;
    if (_$data.containsKey('exact') != other._$data.containsKey('exact')) {
      return false;
    }
    if (l$exact != lOther$exact) {
      return false;
    }
    final l$reached = reached;
    final lOther$reached = other.reached;
    if (_$data.containsKey('reached') != other._$data.containsKey('reached')) {
      return false;
    }
    if (l$reached != lOther$reached) {
      return false;
    }
    final l$like = like;
    final lOther$like = other.like;
    if (_$data.containsKey('like') != other._$data.containsKey('like')) {
      return false;
    }
    if (l$like != lOther$like) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$exact = exact;
    final l$reached = reached;
    final l$like = like;
    return Object.hashAll([
      _$data.containsKey('exact') ? l$exact : const {},
      _$data.containsKey('reached') ? l$reached : const {},
      _$data.containsKey('like') ? l$like : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$TasksReachFiles<TRes> {
  factory CopyWith$Variables$Query$TasksReachFiles(
    Variables$Query$TasksReachFiles instance,
    TRes Function(Variables$Query$TasksReachFiles) then,
  ) = _CopyWithImpl$Variables$Query$TasksReachFiles;

  factory CopyWith$Variables$Query$TasksReachFiles.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$TasksReachFiles;

  TRes call({
    Input$FileFilterType? exact,
    Input$FileFilterType? reached,
    Input$FileFilterType? like,
  });
}

class _CopyWithImpl$Variables$Query$TasksReachFiles<TRes>
    implements CopyWith$Variables$Query$TasksReachFiles<TRes> {
  _CopyWithImpl$Variables$Query$TasksReachFiles(this._instance, this._then);

  final Variables$Query$TasksReachFiles _instance;

  final TRes Function(Variables$Query$TasksReachFiles) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? exact = _undefined,
    Object? reached = _undefined,
    Object? like = _undefined,
  }) => _then(
    Variables$Query$TasksReachFiles._({
      ..._instance._$data,
      if (exact != _undefined) 'exact': (exact as Input$FileFilterType?),
      if (reached != _undefined) 'reached': (reached as Input$FileFilterType?),
      if (like != _undefined) 'like': (like as Input$FileFilterType?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$TasksReachFiles<TRes>
    implements CopyWith$Variables$Query$TasksReachFiles<TRes> {
  _CopyWithStubImpl$Variables$Query$TasksReachFiles(this._res);

  TRes _res;

  call({
    Input$FileFilterType? exact,
    Input$FileFilterType? reached,
    Input$FileFilterType? like,
  }) => _res;
}

class Query$TasksReachFiles {
  Query$TasksReachFiles({
    required this.exact,
    required this.reached,
    required this.like,
    this.$__typename = 'Query',
  });

  factory Query$TasksReachFiles.fromJson(Map<String, dynamic> json) {
    final l$exact = json['exact'];
    final l$reached = json['reached'];
    final l$like = json['like'];
    final l$$__typename = json['__typename'];
    return Query$TasksReachFiles(
      exact: Query$TasksReachFiles$exact.fromJson(
        (l$exact as Map<String, dynamic>),
      ),
      reached: Query$TasksReachFiles$reached.fromJson(
        (l$reached as Map<String, dynamic>),
      ),
      like: Query$TasksReachFiles$like.fromJson(
        (l$like as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$TasksReachFiles$exact exact;

  final Query$TasksReachFiles$reached reached;

  final Query$TasksReachFiles$like like;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$exact = exact;
    _resultData['exact'] = l$exact.toJson();
    final l$reached = reached;
    _resultData['reached'] = l$reached.toJson();
    final l$like = like;
    _resultData['like'] = l$like.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$exact = exact;
    final l$reached = reached;
    final l$like = like;
    final l$$__typename = $__typename;
    return Object.hashAll([l$exact, l$reached, l$like, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$TasksReachFiles || runtimeType != other.runtimeType) {
      return false;
    }
    final l$exact = exact;
    final lOther$exact = other.exact;
    if (l$exact != lOther$exact) {
      return false;
    }
    final l$reached = reached;
    final lOther$reached = other.reached;
    if (l$reached != lOther$reached) {
      return false;
    }
    final l$like = like;
    final lOther$like = other.like;
    if (l$like != lOther$like) {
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

extension UtilityExtension$Query$TasksReachFiles on Query$TasksReachFiles {
  CopyWith$Query$TasksReachFiles<Query$TasksReachFiles> get copyWith =>
      CopyWith$Query$TasksReachFiles(this, (i) => i);
}

abstract class CopyWith$Query$TasksReachFiles<TRes> {
  factory CopyWith$Query$TasksReachFiles(
    Query$TasksReachFiles instance,
    TRes Function(Query$TasksReachFiles) then,
  ) = _CopyWithImpl$Query$TasksReachFiles;

  factory CopyWith$Query$TasksReachFiles.stub(TRes res) =
      _CopyWithStubImpl$Query$TasksReachFiles;

  TRes call({
    Query$TasksReachFiles$exact? exact,
    Query$TasksReachFiles$reached? reached,
    Query$TasksReachFiles$like? like,
    String? $__typename,
  });
  CopyWith$Query$TasksReachFiles$exact<TRes> get exact;
  CopyWith$Query$TasksReachFiles$reached<TRes> get reached;
  CopyWith$Query$TasksReachFiles$like<TRes> get like;
}

class _CopyWithImpl$Query$TasksReachFiles<TRes>
    implements CopyWith$Query$TasksReachFiles<TRes> {
  _CopyWithImpl$Query$TasksReachFiles(this._instance, this._then);

  final Query$TasksReachFiles _instance;

  final TRes Function(Query$TasksReachFiles) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? exact = _undefined,
    Object? reached = _undefined,
    Object? like = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$TasksReachFiles(
      exact: exact == _undefined || exact == null
          ? _instance.exact
          : (exact as Query$TasksReachFiles$exact),
      reached: reached == _undefined || reached == null
          ? _instance.reached
          : (reached as Query$TasksReachFiles$reached),
      like: like == _undefined || like == null
          ? _instance.like
          : (like as Query$TasksReachFiles$like),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$TasksReachFiles$exact<TRes> get exact {
    final local$exact = _instance.exact;
    return CopyWith$Query$TasksReachFiles$exact(
      local$exact,
      (e) => call(exact: e),
    );
  }

  CopyWith$Query$TasksReachFiles$reached<TRes> get reached {
    final local$reached = _instance.reached;
    return CopyWith$Query$TasksReachFiles$reached(
      local$reached,
      (e) => call(reached: e),
    );
  }

  CopyWith$Query$TasksReachFiles$like<TRes> get like {
    final local$like = _instance.like;
    return CopyWith$Query$TasksReachFiles$like(
      local$like,
      (e) => call(like: e),
    );
  }
}

class _CopyWithStubImpl$Query$TasksReachFiles<TRes>
    implements CopyWith$Query$TasksReachFiles<TRes> {
  _CopyWithStubImpl$Query$TasksReachFiles(this._res);

  TRes _res;

  call({
    Query$TasksReachFiles$exact? exact,
    Query$TasksReachFiles$reached? reached,
    Query$TasksReachFiles$like? like,
    String? $__typename,
  }) => _res;

  CopyWith$Query$TasksReachFiles$exact<TRes> get exact =>
      CopyWith$Query$TasksReachFiles$exact.stub(_res);

  CopyWith$Query$TasksReachFiles$reached<TRes> get reached =>
      CopyWith$Query$TasksReachFiles$reached.stub(_res);

  CopyWith$Query$TasksReachFiles$like<TRes> get like =>
      CopyWith$Query$TasksReachFiles$like.stub(_res);
}

const documentNodeQueryTasksReachFiles = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'TasksReachFiles'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'exact')),
          type: NamedTypeNode(
            name: NameNode(value: 'FileFilterType'),
            isNonNull: false,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'reached')),
          type: NamedTypeNode(
            name: NameNode(value: 'FileFilterType'),
            isNonNull: false,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'like')),
          type: NamedTypeNode(
            name: NameNode(value: 'FileFilterType'),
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
            name: NameNode(value: 'findFiles'),
            alias: NameNode(value: 'exact'),
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'file_filter'),
                value: VariableNode(name: NameNode(value: 'exact')),
              ),
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: ObjectValueNode(
                  fields: [
                    ObjectFieldNode(
                      name: NameNode(value: 'per_page'),
                      value: IntValueNode(value: '0'),
                    ),
                  ],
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
            name: NameNode(value: 'findFiles'),
            alias: NameNode(value: 'reached'),
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'file_filter'),
                value: VariableNode(name: NameNode(value: 'reached')),
              ),
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: ObjectValueNode(
                  fields: [
                    ObjectFieldNode(
                      name: NameNode(value: 'per_page'),
                      value: IntValueNode(value: '0'),
                    ),
                  ],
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
            name: NameNode(value: 'findFiles'),
            alias: NameNode(value: 'like'),
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'file_filter'),
                value: VariableNode(name: NameNode(value: 'like')),
              ),
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: ObjectValueNode(
                  fields: [
                    ObjectFieldNode(
                      name: NameNode(value: 'per_page'),
                      value: IntValueNode(value: '0'),
                    ),
                  ],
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
Query$TasksReachFiles _parserFn$Query$TasksReachFiles(
  Map<String, dynamic> data,
) => Query$TasksReachFiles.fromJson(data);
typedef OnQueryComplete$Query$TasksReachFiles = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$TasksReachFiles?,
);

class Options$Query$TasksReachFiles
    extends graphql.QueryOptions<Query$TasksReachFiles> {
  Options$Query$TasksReachFiles({
    String? operationName,
    Variables$Query$TasksReachFiles? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$TasksReachFiles? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$TasksReachFiles? onComplete,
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
                 data == null ? null : _parserFn$Query$TasksReachFiles(data),
               ),
         onError: onError,
         document: documentNodeQueryTasksReachFiles,
         parserFn: _parserFn$Query$TasksReachFiles,
       );

  final OnQueryComplete$Query$TasksReachFiles? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$TasksReachFiles
    extends graphql.WatchQueryOptions<Query$TasksReachFiles> {
  WatchOptions$Query$TasksReachFiles({
    String? operationName,
    Variables$Query$TasksReachFiles? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$TasksReachFiles? typedOptimisticResult,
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
         document: documentNodeQueryTasksReachFiles,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$TasksReachFiles,
       );
}

class FetchMoreOptions$Query$TasksReachFiles extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$TasksReachFiles({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$TasksReachFiles? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryTasksReachFiles,
       );
}

extension ClientExtension$Query$TasksReachFiles on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$TasksReachFiles>> query$TasksReachFiles([
    Options$Query$TasksReachFiles? options,
  ]) async => await this.query(options ?? Options$Query$TasksReachFiles());

  graphql.ObservableQuery<Query$TasksReachFiles> watchQuery$TasksReachFiles([
    WatchOptions$Query$TasksReachFiles? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$TasksReachFiles());

  void writeQuery$TasksReachFiles({
    required Query$TasksReachFiles data,
    Variables$Query$TasksReachFiles? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryTasksReachFiles),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$TasksReachFiles? readQuery$TasksReachFiles({
    Variables$Query$TasksReachFiles? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryTasksReachFiles,
        ),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$TasksReachFiles.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$TasksReachFiles>
useQuery$TasksReachFiles([Options$Query$TasksReachFiles? options]) =>
    graphql_flutter.useQuery(options ?? Options$Query$TasksReachFiles());
graphql.ObservableQuery<Query$TasksReachFiles> useWatchQuery$TasksReachFiles([
  WatchOptions$Query$TasksReachFiles? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$TasksReachFiles(),
);

class Query$TasksReachFiles$Widget
    extends graphql_flutter.Query<Query$TasksReachFiles> {
  Query$TasksReachFiles$Widget({
    widgets.Key? key,
    Options$Query$TasksReachFiles? options,
    required graphql_flutter.QueryBuilder<Query$TasksReachFiles> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$TasksReachFiles(),
         builder: builder,
       );
}

class Query$TasksReachFiles$exact {
  Query$TasksReachFiles$exact({
    required this.count,
    this.$__typename = 'FindFilesResultType',
  });

  factory Query$TasksReachFiles$exact.fromJson(Map<String, dynamic> json) {
    final l$count = json['count'];
    final l$$__typename = json['__typename'];
    return Query$TasksReachFiles$exact(
      count: (l$count as int),
      $__typename: (l$$__typename as String),
    );
  }

  final int count;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$count = count;
    _resultData['count'] = l$count;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$count = count;
    final l$$__typename = $__typename;
    return Object.hashAll([l$count, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$TasksReachFiles$exact ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$count = count;
    final lOther$count = other.count;
    if (l$count != lOther$count) {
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

extension UtilityExtension$Query$TasksReachFiles$exact
    on Query$TasksReachFiles$exact {
  CopyWith$Query$TasksReachFiles$exact<Query$TasksReachFiles$exact>
  get copyWith => CopyWith$Query$TasksReachFiles$exact(this, (i) => i);
}

abstract class CopyWith$Query$TasksReachFiles$exact<TRes> {
  factory CopyWith$Query$TasksReachFiles$exact(
    Query$TasksReachFiles$exact instance,
    TRes Function(Query$TasksReachFiles$exact) then,
  ) = _CopyWithImpl$Query$TasksReachFiles$exact;

  factory CopyWith$Query$TasksReachFiles$exact.stub(TRes res) =
      _CopyWithStubImpl$Query$TasksReachFiles$exact;

  TRes call({int? count, String? $__typename});
}

class _CopyWithImpl$Query$TasksReachFiles$exact<TRes>
    implements CopyWith$Query$TasksReachFiles$exact<TRes> {
  _CopyWithImpl$Query$TasksReachFiles$exact(this._instance, this._then);

  final Query$TasksReachFiles$exact _instance;

  final TRes Function(Query$TasksReachFiles$exact) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? count = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$TasksReachFiles$exact(
          count: count == _undefined || count == null
              ? _instance.count
              : (count as int),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Query$TasksReachFiles$exact<TRes>
    implements CopyWith$Query$TasksReachFiles$exact<TRes> {
  _CopyWithStubImpl$Query$TasksReachFiles$exact(this._res);

  TRes _res;

  call({int? count, String? $__typename}) => _res;
}

class Query$TasksReachFiles$reached {
  Query$TasksReachFiles$reached({
    required this.count,
    this.$__typename = 'FindFilesResultType',
  });

  factory Query$TasksReachFiles$reached.fromJson(Map<String, dynamic> json) {
    final l$count = json['count'];
    final l$$__typename = json['__typename'];
    return Query$TasksReachFiles$reached(
      count: (l$count as int),
      $__typename: (l$$__typename as String),
    );
  }

  final int count;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$count = count;
    _resultData['count'] = l$count;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$count = count;
    final l$$__typename = $__typename;
    return Object.hashAll([l$count, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$TasksReachFiles$reached ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$count = count;
    final lOther$count = other.count;
    if (l$count != lOther$count) {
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

extension UtilityExtension$Query$TasksReachFiles$reached
    on Query$TasksReachFiles$reached {
  CopyWith$Query$TasksReachFiles$reached<Query$TasksReachFiles$reached>
  get copyWith => CopyWith$Query$TasksReachFiles$reached(this, (i) => i);
}

abstract class CopyWith$Query$TasksReachFiles$reached<TRes> {
  factory CopyWith$Query$TasksReachFiles$reached(
    Query$TasksReachFiles$reached instance,
    TRes Function(Query$TasksReachFiles$reached) then,
  ) = _CopyWithImpl$Query$TasksReachFiles$reached;

  factory CopyWith$Query$TasksReachFiles$reached.stub(TRes res) =
      _CopyWithStubImpl$Query$TasksReachFiles$reached;

  TRes call({int? count, String? $__typename});
}

class _CopyWithImpl$Query$TasksReachFiles$reached<TRes>
    implements CopyWith$Query$TasksReachFiles$reached<TRes> {
  _CopyWithImpl$Query$TasksReachFiles$reached(this._instance, this._then);

  final Query$TasksReachFiles$reached _instance;

  final TRes Function(Query$TasksReachFiles$reached) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? count = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$TasksReachFiles$reached(
          count: count == _undefined || count == null
              ? _instance.count
              : (count as int),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Query$TasksReachFiles$reached<TRes>
    implements CopyWith$Query$TasksReachFiles$reached<TRes> {
  _CopyWithStubImpl$Query$TasksReachFiles$reached(this._res);

  TRes _res;

  call({int? count, String? $__typename}) => _res;
}

class Query$TasksReachFiles$like {
  Query$TasksReachFiles$like({
    required this.count,
    this.$__typename = 'FindFilesResultType',
  });

  factory Query$TasksReachFiles$like.fromJson(Map<String, dynamic> json) {
    final l$count = json['count'];
    final l$$__typename = json['__typename'];
    return Query$TasksReachFiles$like(
      count: (l$count as int),
      $__typename: (l$$__typename as String),
    );
  }

  final int count;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$count = count;
    _resultData['count'] = l$count;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$count = count;
    final l$$__typename = $__typename;
    return Object.hashAll([l$count, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$TasksReachFiles$like ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$count = count;
    final lOther$count = other.count;
    if (l$count != lOther$count) {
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

extension UtilityExtension$Query$TasksReachFiles$like
    on Query$TasksReachFiles$like {
  CopyWith$Query$TasksReachFiles$like<Query$TasksReachFiles$like>
  get copyWith => CopyWith$Query$TasksReachFiles$like(this, (i) => i);
}

abstract class CopyWith$Query$TasksReachFiles$like<TRes> {
  factory CopyWith$Query$TasksReachFiles$like(
    Query$TasksReachFiles$like instance,
    TRes Function(Query$TasksReachFiles$like) then,
  ) = _CopyWithImpl$Query$TasksReachFiles$like;

  factory CopyWith$Query$TasksReachFiles$like.stub(TRes res) =
      _CopyWithStubImpl$Query$TasksReachFiles$like;

  TRes call({int? count, String? $__typename});
}

class _CopyWithImpl$Query$TasksReachFiles$like<TRes>
    implements CopyWith$Query$TasksReachFiles$like<TRes> {
  _CopyWithImpl$Query$TasksReachFiles$like(this._instance, this._then);

  final Query$TasksReachFiles$like _instance;

  final TRes Function(Query$TasksReachFiles$like) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? count = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$TasksReachFiles$like(
          count: count == _undefined || count == null
              ? _instance.count
              : (count as int),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Query$TasksReachFiles$like<TRes>
    implements CopyWith$Query$TasksReachFiles$like<TRes> {
  _CopyWithStubImpl$Query$TasksReachFiles$like(this._res);

  TRes _res;

  call({int? count, String? $__typename}) => _res;
}

class Variables$Query$TasksReachFolders {
  factory Variables$Query$TasksReachFolders({
    Input$FolderFilterType? foldersExact,
    Input$FolderFilterType? foldersLike,
  }) => Variables$Query$TasksReachFolders._({
    if (foldersExact != null) r'foldersExact': foldersExact,
    if (foldersLike != null) r'foldersLike': foldersLike,
  });

  Variables$Query$TasksReachFolders._(this._$data);

  factory Variables$Query$TasksReachFolders.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('foldersExact')) {
      final l$foldersExact = data['foldersExact'];
      result$data['foldersExact'] = l$foldersExact == null
          ? null
          : Input$FolderFilterType.fromJson(
              (l$foldersExact as Map<String, dynamic>),
            );
    }
    if (data.containsKey('foldersLike')) {
      final l$foldersLike = data['foldersLike'];
      result$data['foldersLike'] = l$foldersLike == null
          ? null
          : Input$FolderFilterType.fromJson(
              (l$foldersLike as Map<String, dynamic>),
            );
    }
    return Variables$Query$TasksReachFolders._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$FolderFilterType? get foldersExact =>
      (_$data['foldersExact'] as Input$FolderFilterType?);

  Input$FolderFilterType? get foldersLike =>
      (_$data['foldersLike'] as Input$FolderFilterType?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('foldersExact')) {
      final l$foldersExact = foldersExact;
      result$data['foldersExact'] = l$foldersExact?.toJson();
    }
    if (_$data.containsKey('foldersLike')) {
      final l$foldersLike = foldersLike;
      result$data['foldersLike'] = l$foldersLike?.toJson();
    }
    return result$data;
  }

  CopyWith$Variables$Query$TasksReachFolders<Variables$Query$TasksReachFolders>
  get copyWith => CopyWith$Variables$Query$TasksReachFolders(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$TasksReachFolders ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$foldersExact = foldersExact;
    final lOther$foldersExact = other.foldersExact;
    if (_$data.containsKey('foldersExact') !=
        other._$data.containsKey('foldersExact')) {
      return false;
    }
    if (l$foldersExact != lOther$foldersExact) {
      return false;
    }
    final l$foldersLike = foldersLike;
    final lOther$foldersLike = other.foldersLike;
    if (_$data.containsKey('foldersLike') !=
        other._$data.containsKey('foldersLike')) {
      return false;
    }
    if (l$foldersLike != lOther$foldersLike) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$foldersExact = foldersExact;
    final l$foldersLike = foldersLike;
    return Object.hashAll([
      _$data.containsKey('foldersExact') ? l$foldersExact : const {},
      _$data.containsKey('foldersLike') ? l$foldersLike : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$TasksReachFolders<TRes> {
  factory CopyWith$Variables$Query$TasksReachFolders(
    Variables$Query$TasksReachFolders instance,
    TRes Function(Variables$Query$TasksReachFolders) then,
  ) = _CopyWithImpl$Variables$Query$TasksReachFolders;

  factory CopyWith$Variables$Query$TasksReachFolders.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$TasksReachFolders;

  TRes call({
    Input$FolderFilterType? foldersExact,
    Input$FolderFilterType? foldersLike,
  });
}

class _CopyWithImpl$Variables$Query$TasksReachFolders<TRes>
    implements CopyWith$Variables$Query$TasksReachFolders<TRes> {
  _CopyWithImpl$Variables$Query$TasksReachFolders(this._instance, this._then);

  final Variables$Query$TasksReachFolders _instance;

  final TRes Function(Variables$Query$TasksReachFolders) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? foldersExact = _undefined,
    Object? foldersLike = _undefined,
  }) => _then(
    Variables$Query$TasksReachFolders._({
      ..._instance._$data,
      if (foldersExact != _undefined)
        'foldersExact': (foldersExact as Input$FolderFilterType?),
      if (foldersLike != _undefined)
        'foldersLike': (foldersLike as Input$FolderFilterType?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$TasksReachFolders<TRes>
    implements CopyWith$Variables$Query$TasksReachFolders<TRes> {
  _CopyWithStubImpl$Variables$Query$TasksReachFolders(this._res);

  TRes _res;

  call({
    Input$FolderFilterType? foldersExact,
    Input$FolderFilterType? foldersLike,
  }) => _res;
}

class Query$TasksReachFolders {
  Query$TasksReachFolders({
    required this.foldersExact,
    required this.foldersLike,
    this.$__typename = 'Query',
  });

  factory Query$TasksReachFolders.fromJson(Map<String, dynamic> json) {
    final l$foldersExact = json['foldersExact'];
    final l$foldersLike = json['foldersLike'];
    final l$$__typename = json['__typename'];
    return Query$TasksReachFolders(
      foldersExact: Query$TasksReachFolders$foldersExact.fromJson(
        (l$foldersExact as Map<String, dynamic>),
      ),
      foldersLike: Query$TasksReachFolders$foldersLike.fromJson(
        (l$foldersLike as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$TasksReachFolders$foldersExact foldersExact;

  final Query$TasksReachFolders$foldersLike foldersLike;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$foldersExact = foldersExact;
    _resultData['foldersExact'] = l$foldersExact.toJson();
    final l$foldersLike = foldersLike;
    _resultData['foldersLike'] = l$foldersLike.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$foldersExact = foldersExact;
    final l$foldersLike = foldersLike;
    final l$$__typename = $__typename;
    return Object.hashAll([l$foldersExact, l$foldersLike, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$TasksReachFolders || runtimeType != other.runtimeType) {
      return false;
    }
    final l$foldersExact = foldersExact;
    final lOther$foldersExact = other.foldersExact;
    if (l$foldersExact != lOther$foldersExact) {
      return false;
    }
    final l$foldersLike = foldersLike;
    final lOther$foldersLike = other.foldersLike;
    if (l$foldersLike != lOther$foldersLike) {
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

extension UtilityExtension$Query$TasksReachFolders on Query$TasksReachFolders {
  CopyWith$Query$TasksReachFolders<Query$TasksReachFolders> get copyWith =>
      CopyWith$Query$TasksReachFolders(this, (i) => i);
}

abstract class CopyWith$Query$TasksReachFolders<TRes> {
  factory CopyWith$Query$TasksReachFolders(
    Query$TasksReachFolders instance,
    TRes Function(Query$TasksReachFolders) then,
  ) = _CopyWithImpl$Query$TasksReachFolders;

  factory CopyWith$Query$TasksReachFolders.stub(TRes res) =
      _CopyWithStubImpl$Query$TasksReachFolders;

  TRes call({
    Query$TasksReachFolders$foldersExact? foldersExact,
    Query$TasksReachFolders$foldersLike? foldersLike,
    String? $__typename,
  });
  CopyWith$Query$TasksReachFolders$foldersExact<TRes> get foldersExact;
  CopyWith$Query$TasksReachFolders$foldersLike<TRes> get foldersLike;
}

class _CopyWithImpl$Query$TasksReachFolders<TRes>
    implements CopyWith$Query$TasksReachFolders<TRes> {
  _CopyWithImpl$Query$TasksReachFolders(this._instance, this._then);

  final Query$TasksReachFolders _instance;

  final TRes Function(Query$TasksReachFolders) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? foldersExact = _undefined,
    Object? foldersLike = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$TasksReachFolders(
      foldersExact: foldersExact == _undefined || foldersExact == null
          ? _instance.foldersExact
          : (foldersExact as Query$TasksReachFolders$foldersExact),
      foldersLike: foldersLike == _undefined || foldersLike == null
          ? _instance.foldersLike
          : (foldersLike as Query$TasksReachFolders$foldersLike),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$TasksReachFolders$foldersExact<TRes> get foldersExact {
    final local$foldersExact = _instance.foldersExact;
    return CopyWith$Query$TasksReachFolders$foldersExact(
      local$foldersExact,
      (e) => call(foldersExact: e),
    );
  }

  CopyWith$Query$TasksReachFolders$foldersLike<TRes> get foldersLike {
    final local$foldersLike = _instance.foldersLike;
    return CopyWith$Query$TasksReachFolders$foldersLike(
      local$foldersLike,
      (e) => call(foldersLike: e),
    );
  }
}

class _CopyWithStubImpl$Query$TasksReachFolders<TRes>
    implements CopyWith$Query$TasksReachFolders<TRes> {
  _CopyWithStubImpl$Query$TasksReachFolders(this._res);

  TRes _res;

  call({
    Query$TasksReachFolders$foldersExact? foldersExact,
    Query$TasksReachFolders$foldersLike? foldersLike,
    String? $__typename,
  }) => _res;

  CopyWith$Query$TasksReachFolders$foldersExact<TRes> get foldersExact =>
      CopyWith$Query$TasksReachFolders$foldersExact.stub(_res);

  CopyWith$Query$TasksReachFolders$foldersLike<TRes> get foldersLike =>
      CopyWith$Query$TasksReachFolders$foldersLike.stub(_res);
}

const documentNodeQueryTasksReachFolders = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'TasksReachFolders'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'foldersExact')),
          type: NamedTypeNode(
            name: NameNode(value: 'FolderFilterType'),
            isNonNull: false,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'foldersLike')),
          type: NamedTypeNode(
            name: NameNode(value: 'FolderFilterType'),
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
            alias: NameNode(value: 'foldersExact'),
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'folder_filter'),
                value: VariableNode(name: NameNode(value: 'foldersExact')),
              ),
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: ObjectValueNode(
                  fields: [
                    ObjectFieldNode(
                      name: NameNode(value: 'per_page'),
                      value: IntValueNode(value: '0'),
                    ),
                  ],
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
            name: NameNode(value: 'findFolders'),
            alias: NameNode(value: 'foldersLike'),
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'folder_filter'),
                value: VariableNode(name: NameNode(value: 'foldersLike')),
              ),
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: ObjectValueNode(
                  fields: [
                    ObjectFieldNode(
                      name: NameNode(value: 'per_page'),
                      value: IntValueNode(value: '0'),
                    ),
                  ],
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
Query$TasksReachFolders _parserFn$Query$TasksReachFolders(
  Map<String, dynamic> data,
) => Query$TasksReachFolders.fromJson(data);
typedef OnQueryComplete$Query$TasksReachFolders = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$TasksReachFolders?,
);

class Options$Query$TasksReachFolders
    extends graphql.QueryOptions<Query$TasksReachFolders> {
  Options$Query$TasksReachFolders({
    String? operationName,
    Variables$Query$TasksReachFolders? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$TasksReachFolders? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$TasksReachFolders? onComplete,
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
                 data == null ? null : _parserFn$Query$TasksReachFolders(data),
               ),
         onError: onError,
         document: documentNodeQueryTasksReachFolders,
         parserFn: _parserFn$Query$TasksReachFolders,
       );

  final OnQueryComplete$Query$TasksReachFolders? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$TasksReachFolders
    extends graphql.WatchQueryOptions<Query$TasksReachFolders> {
  WatchOptions$Query$TasksReachFolders({
    String? operationName,
    Variables$Query$TasksReachFolders? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$TasksReachFolders? typedOptimisticResult,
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
         document: documentNodeQueryTasksReachFolders,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$TasksReachFolders,
       );
}

class FetchMoreOptions$Query$TasksReachFolders
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$TasksReachFolders({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$TasksReachFolders? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryTasksReachFolders,
       );
}

extension ClientExtension$Query$TasksReachFolders on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$TasksReachFolders>> query$TasksReachFolders([
    Options$Query$TasksReachFolders? options,
  ]) async => await this.query(options ?? Options$Query$TasksReachFolders());

  graphql.ObservableQuery<Query$TasksReachFolders>
  watchQuery$TasksReachFolders([
    WatchOptions$Query$TasksReachFolders? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$TasksReachFolders());

  void writeQuery$TasksReachFolders({
    required Query$TasksReachFolders data,
    Variables$Query$TasksReachFolders? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(
        document: documentNodeQueryTasksReachFolders,
      ),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$TasksReachFolders? readQuery$TasksReachFolders({
    Variables$Query$TasksReachFolders? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryTasksReachFolders,
        ),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$TasksReachFolders.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$TasksReachFolders>
useQuery$TasksReachFolders([Options$Query$TasksReachFolders? options]) =>
    graphql_flutter.useQuery(options ?? Options$Query$TasksReachFolders());
graphql.ObservableQuery<Query$TasksReachFolders>
useWatchQuery$TasksReachFolders([
  WatchOptions$Query$TasksReachFolders? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$TasksReachFolders(),
);

class Query$TasksReachFolders$Widget
    extends graphql_flutter.Query<Query$TasksReachFolders> {
  Query$TasksReachFolders$Widget({
    widgets.Key? key,
    Options$Query$TasksReachFolders? options,
    required graphql_flutter.QueryBuilder<Query$TasksReachFolders> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$TasksReachFolders(),
         builder: builder,
       );
}

class Query$TasksReachFolders$foldersExact {
  Query$TasksReachFolders$foldersExact({
    required this.count,
    this.$__typename = 'FindFoldersResultType',
  });

  factory Query$TasksReachFolders$foldersExact.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$count = json['count'];
    final l$$__typename = json['__typename'];
    return Query$TasksReachFolders$foldersExact(
      count: (l$count as int),
      $__typename: (l$$__typename as String),
    );
  }

  final int count;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$count = count;
    _resultData['count'] = l$count;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$count = count;
    final l$$__typename = $__typename;
    return Object.hashAll([l$count, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$TasksReachFolders$foldersExact ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$count = count;
    final lOther$count = other.count;
    if (l$count != lOther$count) {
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

extension UtilityExtension$Query$TasksReachFolders$foldersExact
    on Query$TasksReachFolders$foldersExact {
  CopyWith$Query$TasksReachFolders$foldersExact<
    Query$TasksReachFolders$foldersExact
  >
  get copyWith => CopyWith$Query$TasksReachFolders$foldersExact(this, (i) => i);
}

abstract class CopyWith$Query$TasksReachFolders$foldersExact<TRes> {
  factory CopyWith$Query$TasksReachFolders$foldersExact(
    Query$TasksReachFolders$foldersExact instance,
    TRes Function(Query$TasksReachFolders$foldersExact) then,
  ) = _CopyWithImpl$Query$TasksReachFolders$foldersExact;

  factory CopyWith$Query$TasksReachFolders$foldersExact.stub(TRes res) =
      _CopyWithStubImpl$Query$TasksReachFolders$foldersExact;

  TRes call({int? count, String? $__typename});
}

class _CopyWithImpl$Query$TasksReachFolders$foldersExact<TRes>
    implements CopyWith$Query$TasksReachFolders$foldersExact<TRes> {
  _CopyWithImpl$Query$TasksReachFolders$foldersExact(
    this._instance,
    this._then,
  );

  final Query$TasksReachFolders$foldersExact _instance;

  final TRes Function(Query$TasksReachFolders$foldersExact) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? count = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$TasksReachFolders$foldersExact(
          count: count == _undefined || count == null
              ? _instance.count
              : (count as int),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Query$TasksReachFolders$foldersExact<TRes>
    implements CopyWith$Query$TasksReachFolders$foldersExact<TRes> {
  _CopyWithStubImpl$Query$TasksReachFolders$foldersExact(this._res);

  TRes _res;

  call({int? count, String? $__typename}) => _res;
}

class Query$TasksReachFolders$foldersLike {
  Query$TasksReachFolders$foldersLike({
    required this.count,
    this.$__typename = 'FindFoldersResultType',
  });

  factory Query$TasksReachFolders$foldersLike.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$count = json['count'];
    final l$$__typename = json['__typename'];
    return Query$TasksReachFolders$foldersLike(
      count: (l$count as int),
      $__typename: (l$$__typename as String),
    );
  }

  final int count;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$count = count;
    _resultData['count'] = l$count;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$count = count;
    final l$$__typename = $__typename;
    return Object.hashAll([l$count, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$TasksReachFolders$foldersLike ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$count = count;
    final lOther$count = other.count;
    if (l$count != lOther$count) {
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

extension UtilityExtension$Query$TasksReachFolders$foldersLike
    on Query$TasksReachFolders$foldersLike {
  CopyWith$Query$TasksReachFolders$foldersLike<
    Query$TasksReachFolders$foldersLike
  >
  get copyWith => CopyWith$Query$TasksReachFolders$foldersLike(this, (i) => i);
}

abstract class CopyWith$Query$TasksReachFolders$foldersLike<TRes> {
  factory CopyWith$Query$TasksReachFolders$foldersLike(
    Query$TasksReachFolders$foldersLike instance,
    TRes Function(Query$TasksReachFolders$foldersLike) then,
  ) = _CopyWithImpl$Query$TasksReachFolders$foldersLike;

  factory CopyWith$Query$TasksReachFolders$foldersLike.stub(TRes res) =
      _CopyWithStubImpl$Query$TasksReachFolders$foldersLike;

  TRes call({int? count, String? $__typename});
}

class _CopyWithImpl$Query$TasksReachFolders$foldersLike<TRes>
    implements CopyWith$Query$TasksReachFolders$foldersLike<TRes> {
  _CopyWithImpl$Query$TasksReachFolders$foldersLike(this._instance, this._then);

  final Query$TasksReachFolders$foldersLike _instance;

  final TRes Function(Query$TasksReachFolders$foldersLike) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? count = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$TasksReachFolders$foldersLike(
          count: count == _undefined || count == null
              ? _instance.count
              : (count as int),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Query$TasksReachFolders$foldersLike<TRes>
    implements CopyWith$Query$TasksReachFolders$foldersLike<TRes> {
  _CopyWithStubImpl$Query$TasksReachFolders$foldersLike(this._res);

  TRes _res;

  call({int? count, String? $__typename}) => _res;
}
